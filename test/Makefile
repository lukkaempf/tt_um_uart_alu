# Makefile
# See https://docs.cocotb.org/en/stable/quickstart.html for more info
# Requires: cocotb and iverilog (use the project dev container or: pip install cocotb)

ifeq ($(shell which cocotb-config 2>/dev/null),)
  $(error cocotb-config not found. Run tests inside the dev container, or: pip install cocotb iverilog)
endif

# defaults
SIM ?= icarus
FST ?= -fst # Use more efficient FST format
TOPLEVEL_LANG ?= verilog
SRC_DIR = $(PWD)/../src
PROJECT_SOURCES = project.v alu.v baud_gen.v uart_rx.v uart_tx.v uart_alu_fsm.v

# ALU-only test target
ifneq ($(filter test-alu,$(MAKECMDGOALS)),)
  PROJECT_SOURCES = alu.v
  TOPLEVEL = tb_alu
  COCOTB_TEST_MODULES = test_alu
  VERILOG_SOURCES = $(addprefix $(SRC_DIR)/,$(PROJECT_SOURCES)) $(PWD)/tb_alu.v
else
ifneq ($(filter test-uart,$(MAKECMDGOALS)),)
  PROJECT_SOURCES = baud_gen.v uart_rx.v uart_tx.v
  TOPLEVEL = tb_uart
  COCOTB_TEST_MODULES = test_uart
  VERILOG_SOURCES = $(addprefix $(SRC_DIR)/,$(PROJECT_SOURCES)) $(PWD)/tb_uart.v
else
  ifneq ($(GATES),yes)
    VERILOG_SOURCES += $(addprefix $(SRC_DIR)/,$(PROJECT_SOURCES))
  endif
endif
endif

ifneq ($(GATES),yes)

# RTL simulation: separate dir per target so "make" / "make test-alu" / "make test-uart" don't share sim.vvp
ifneq ($(filter test-alu,$(MAKECMDGOALS)),)
  SIM_BUILD = sim_build/alu
else
ifneq ($(filter test-uart,$(MAKECMDGOALS)),)
  SIM_BUILD = sim_build/uart
else
  SIM_BUILD = sim_build/rtl
endif
endif

else

# Gate level simulation:
SIM_BUILD				= sim_build/gl
COMPILE_ARGS    += -DGL_TEST
COMPILE_ARGS    += -DFUNCTIONAL
COMPILE_ARGS    += -DSIM
export GL_TEST = 1
VERILOG_SOURCES += $(PDK_ROOT)/ihp-sg13g2/libs.ref/sg13g2_io/verilog/sg13g2_io.v
VERILOG_SOURCES += $(PDK_ROOT)/ihp-sg13g2/libs.ref/sg13g2_stdcell/verilog/sg13g2_stdcell.v

# this gets copied in by the GDS action workflow
VERILOG_SOURCES += $(PWD)/gate_level_netlist.v

endif

# Allow sharing configuration between design and testbench via `include`:
COMPILE_ARGS 		+= -I$(SRC_DIR)

# Include the testbench sources (main tb.v unless test-alu / test-uart):
ifneq ($(filter test-alu,$(MAKECMDGOALS)),)
  VERILOG_SOURCES +=
  TOPLEVEL = tb_alu
  COCOTB_TEST_MODULES = test_alu
else
ifneq ($(filter test-uart,$(MAKECMDGOALS)),)
  VERILOG_SOURCES +=
  TOPLEVEL = tb_uart
  COCOTB_TEST_MODULES = test_uart
else
  VERILOG_SOURCES += $(PWD)/uart_tb_sender.v $(PWD)/tb.v
  TOPLEVEL = tb
  COCOTB_TEST_MODULES = test
endif
endif

# Default target: run tests that pass. Full UART-ALU integration: make test-full
.PHONY: all test-full
all: test-alu test-uart
test-full: results.xml

# include cocotb's make rules to take care of the simulator setup
include $(shell cocotb-config --makefiles)/Makefile.sim

# Ensure default "make" rebuilds sim_build/rtl (run before compiling rtl, not after)
.PHONY: force-rtl-rebuild
force-rtl-rebuild:
	rm -f sim_build/rtl/sim.vvp sim_build/rtl/cmds.f
sim_build/rtl/sim.vvp: force-rtl-rebuild

# Force rerun of test (remove results.xml so results.xml is rebuilt)
.PHONY: test-alu test-uart force-alu force-uart
force-alu:
	rm -f results.xml
force-uart:
	rm -f results.xml

test-alu: force-alu results.xml
test-uart: force-uart results.xml
