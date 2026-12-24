# Verilog Port

RTL description of **A Digital Clockwork Simulator**, simulated with Icarus Verilog. See the [main README](../README.md) for the project itself.

## Dependencies

```bash
sudo dnf install iverilog make       # Fedora
sudo apt install iverilog make       # Debian/Ubuntu
```

## Build and Run

Run these inside `verilog/`:

| Command          | Description                              |
|------------------|------------------------------------------|
| `make`           | Compiles everything                      |
| `make main`      | Compiles `main.v` with chips and modules |
| `make top`       | Compiles the top testbench               |
| `make run`       | Compiles and runs the top testbench      |
| `make chips`     | Compiles all chip testbenches            |
| `make tb_<chip>` | Compiles one testbench                   |
| `make <chip>`    | Compiles and runs one testbench          |
| `make clean`     | Removes the files in `sim/`              |
| `make help`      | Lists the commands                       |

Example: `make cd4013`. In the chip testbenches, press `Enter` to advance and `Ctrl+D` to exit.

## Project Structure

```
verilog
├── rtl
│   ├── chips          # one module per chip
│   ├── modules        # digital_clockwork, digital_alarm, frequency_generator
│   └── top            # main.v
├── sim                # build output
├── tb
│   ├── chips          # tb_<chip>.v
│   └── top            # tb_top.v
├── Makefile
└── README.md
```

## Limitations

* The top testbench does not read the keyboard: keys are set inside `tb/top/tb_top.v`.
* The simulation does not run in real time :(