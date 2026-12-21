/*
    Reads keyboard events via libevdev from the raw kernel devices.
    Scans /dev/input and listens to every device that looks like a keyboard.
*/

#include "keyboard.hpp"

#include <iostream>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <string>
#include <cerrno>

#include <libevdev/libevdev.h>
#include <dirent.h>
#include <fcntl.h>
#include <unistd.h>


// One opened input device: its file descriptor and its libevdev handle.
struct Device {
    int fd;
    struct libevdev* dev;
};

static std::vector<Device> devices;
static KeyState state = {false, false, false, false, false, false};


/*
    Checks whether a device is a keyboard.
    A device qualifies if it supports key events (EV_KEY) and has all the keys this program uses (F, S, P, A, R, D). 
    This filters out mice, power buttons, webcams, etc.
*/
static bool isKeyboard(struct libevdev* d){
    if(!libevdev_has_event_type(d, EV_KEY)) return false;

    const int needed[] = {KEY_F, KEY_S, KEY_P, KEY_A, KEY_R, KEY_D};
    for(int key : needed){
        if(!libevdev_has_event_code(d, EV_KEY, key)) return false;
    }
    return true;
}


/*
    Scans /dev/input/event*, opens every device in non-blocking mode and keeps only the ones that are keyboards. 
    Exits with an error if none is found (and hints at a permission problem when that is the cause).
*/
void initKeyboard(){
    DIR* dir = opendir("/dev/input");
    if(!dir){
        std::cerr << "Couldn't open /dev/input\n";
        exit(EXIT_FAILURE);
    }

    bool permissionDenied = false;
    struct dirent* entry;

    while((entry = readdir(dir)) != nullptr){
        if(strncmp(entry->d_name, "event", 5) != 0) continue;

        std::string path = std::string("/dev/input/") + entry->d_name;

        int fd = open(path.c_str(), O_RDONLY | O_NONBLOCK);
        if(fd < 0){
            if(errno == EACCES) permissionDenied = true;
            continue;
        }

        struct libevdev* dev = nullptr;
        if(libevdev_new_from_fd(fd, &dev) < 0){
            close(fd);
            continue;
        }

        if(isKeyboard(dev)){
            devices.push_back({fd, dev});
        } else {
            libevdev_free(dev);
            close(fd);
        }
    }
    closedir(dir);

    if(devices.empty()){
        std::cerr << "No keyboard found";
        if(permissionDenied) std::cerr << " (permission denied: run with sudo or add your user to the 'input' group)";
        std::cerr << "\n";
        exit(EXIT_FAILURE);
    }
}


/*
    Updates the global key state from a single input event.
    Press (1) and autorepeat (2) set the key to true; release (0) sets it to false.
    Non-key events (like EV_SYN) are ignored.
*/
static void handleEvent(const input_event& ev){
    if(ev.type != EV_KEY) return;

    bool down = (ev.value != 0);   // 1 = press, 2 = autorepeat, 0 = release

    switch(ev.code){
        case KEY_F: state.F = down; break;
        case KEY_S: state.S = down; break;
        case KEY_P: state.P = down; break;
        case KEY_A: state.A = down; break;
        case KEY_R: state.R = down; break;
        case KEY_D: state.D = down; break;
    }
}


/*
    Reads all pending events from every opened keyboard (non-blocking) and returns the current state of the tracked keys.
    Handles buffer overflow (SYN_DROPPED) by resyncing, and removes a keyboard from the list if it gets unplugged.
*/
KeyState pollKeys(){
    for(size_t i = 0; i < devices.size(); ){
        struct input_event ev;
        unsigned int flags = LIBEVDEV_READ_FLAG_NORMAL;
        int rc;
        bool removed = false;

        // drain every pending event from this device
        while(true){
            rc = libevdev_next_event(devices[i].dev, flags, &ev);

            if(rc == LIBEVDEV_READ_STATUS_SYNC){
                flags = LIBEVDEV_READ_FLAG_SYNC;   // kernel buffer overflowed, resync
                handleEvent(ev);
            } else if(rc == LIBEVDEV_READ_STATUS_SUCCESS){
                flags = LIBEVDEV_READ_FLAG_NORMAL;
                handleEvent(ev);
            } else if(rc == -EAGAIN){
                break;                              // no more events right now
            } else {
                // -ENODEV etc: keyboard was disconnected
                libevdev_free(devices[i].dev);
                close(devices[i].fd);
                devices.erase(devices.begin() + i);
                removed = true;
                break;
            }
        }

        if(!removed) i++;
    }

    return state;
}


/*
    Releases all resources: frees every libevdev handle and closes every file descriptor opened by initKeyboard().
*/
void closeKeyboard(){
    for(auto& d : devices){
        libevdev_free(d.dev);
        close(d.fd);
    }
    devices.clear();
}


/*
    Prepares the terminal: clears the screen and disables echo so the pressed keys don't get printed on screen.
*/
void terminalSetup(){
    system("clear");
    system("stty -echo");
}


/*
    Restores the terminal to its normal behavior (re-enables echo).
    Call this before the program exits.
*/
void terminalTeardown(){
    system("stty echo");
}