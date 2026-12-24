IVERILOG := iverilog
VVP      := vvp
FLAGS    := -g2012 -Wall -Wno-timescale
SIM      := sim

CHIPS_SRC   := $(wildcard rtl/chips/*.v)
MODULES_SRC := $(wildcard rtl/modules/*.v)
TOP_SRC     := rtl/top/main.v
RTL         := $(CHIPS_SRC) $(MODULES_SRC) $(TOP_SRC)

# one chip for each tb/chips/tb_<chip>.v
CHIPS := $(patsubst tb/chips/tb_%.v,%,$(wildcard tb/chips/tb_*.v))
TBS   := $(addprefix tb_,$(CHIPS))

.DEFAULT_GOAL := all
.PHONY: all main top run chips help clean $(CHIPS) $(TBS)


#
# PROJECT
#

all: main top chips

main: $(SIM)/main

top: $(SIM)/tb_top

run: $(SIM)/tb_top
	$(VVP) -n $<

$(SIM)/main: $(RTL) | $(SIM)
	$(IVERILOG) $(FLAGS) -s main -o $@ $(RTL)

$(SIM)/tb_top: $(RTL) tb/top/tb_top.v | $(SIM)
	$(IVERILOG) $(FLAGS) -s tb_top -o $@ $(RTL) tb/top/tb_top.v


#
# CHIPS
#

chips: $(addprefix $(SIM)/,$(TBS))

$(SIM)/tb_%: rtl/chips/%.v tb/chips/tb_%.v | $(SIM)
	$(IVERILOG) $(FLAGS) -s tb_$* -o $@ $^

# make tb_cd4013 -> compiles only
$(TBS): tb_%: $(SIM)/tb_%

# make cd4013    -> compiles and runs
$(CHIPS): %: $(SIM)/tb_%
	$(VVP) -n $<


#
# UTILITIES
#

$(SIM):
	mkdir -p $@

clean:
	rm -rf $(SIM)/*

help:
	@echo "make             compiles everything"
	@echo "make main        compiles main.v (with chips and modules)"
	@echo "make top         compiles tb_top"
	@echo "make run         compiles and runs tb_top"
	@echo "make chips       compiles all chip testbenches"
	@echo "make tb_<chip>   compiles one testbench"
	@echo "make <chip>      compiles and runs one testbench"
	@echo "make clean       removes the files in $(SIM)/"
	@echo "chips: $(CHIPS)"