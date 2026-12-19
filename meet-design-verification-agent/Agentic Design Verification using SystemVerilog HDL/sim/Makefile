#-----------------------------------------------------------------------------
# Makefile: ALU 4-bit Simulation
# Description: Build and simulation targets for Icarus Verilog
#-----------------------------------------------------------------------------

# Project paths
PROJECT_ROOT := $(shell pwd)/..
RTL_DIR      := $(PROJECT_ROOT)/rtl
TB_DIR       := $(PROJECT_ROOT)/tb
SIM_DIR      := $(PROJECT_ROOT)/sim
WAVES_DIR    := $(PROJECT_ROOT)/waves
RESULTS_DIR  := $(PROJECT_ROOT)/results

# Tools
IVERILOG     ?= iverilog
VVP          ?= vvp
GTKWAVE      ?= gtkwave

# Icarus Verilog flags
IVERILOG_FLAGS := -g2005 -Wall

# Source files
RTL_SRCS  := $(RTL_DIR)/alu_4bit.v
TB_SRCS   := $(TB_DIR)/tb_alu_4bit.v
ALL_SRCS  := $(RTL_SRCS) $(TB_SRCS)

# Output files
SIM_EXE   := $(SIM_DIR)/alu_sim
VCD_FILE  := $(WAVES_DIR)/alu_4bit.vcd
REPORT_FILE := $(RESULTS_DIR)/simulation_report.md

# Default target
.PHONY: all
all: sim

# Compile the design
.PHONY: compile
compile: $(SIM_EXE)

$(SIM_EXE): $(ALL_SRCS) | $(SIM_DIR) $(WAVES_DIR) $(RESULTS_DIR)
	@echo "Compiling with Icarus Verilog..."
	$(IVERILOG) $(IVERILOG_FLAGS) -o $@ $(RTL_SRCS) $(TB_SRCS)
	@echo "Compilation successful"

# Run simulation
.PHONY: sim
sim: compile
	@echo "Running simulation..."
	@$(VVP) $(SIM_EXE) 2>&1 | tee $(RESULTS_DIR)/simulation.log
	@echo "Simulation completed"

# Run simulation and capture exit code
.PHONY: sim-check
sim-check: compile
	@echo "Running simulation with status check..."
	@$(VVP) $(SIM_EXE) 2>&1 | tee $(RESULTS_DIR)/simulation.log; \
	EXIT_CODE=$${PIPESTATUS[0]}; \
	if [ $$EXIT_CODE -eq 0 ]; then \
		echo "Simulation: SUCCESS"; \
	else \
		echo "Simulation: FAILED (exit code $$EXIT_CODE)"; \
	fi; \
	exit $$EXIT_CODE

# Generate simulation report
.PHONY: report
report: sim
	@echo "Generating simulation report..."
	@bash $(SIM_DIR)/run_sim.sh

# View waveform with GTKWave
.PHONY: wave
wave: $(VCD_FILE)
	@echo "Opening waveform in GTKWave..."
	$(GTKWAVE) $(VCD_FILE) &

# View waveform with GTKWave (blocking)
.PHONY: wave-wait
wave-wait: $(VCD_FILE)
	@echo "Opening waveform in GTKWave (wait for close)..."
	$(GTKWAVE) $(VCD_FILE)

# Clean build artifacts
.PHONY: clean
clean:
	@echo "Cleaning build artifacts..."
	rm -f $(SIM_EXE) $(VCD_FILE) $(REPORT_FILE) $(RESULTS_DIR)/simulation.log
	@echo "Clean complete"

# Clean everything including directories
.PHONY: distclean
distclean: clean
	rm -rf $(SIM_DIR) $(WAVES_DIR) $(RESULTS_DIR)

# Check tool versions
.PHONY: version
version:
	@echo "Tool Versions:"
	@$(IVERILOG) -V
	@$(VVP) -V
	@$(GTKWAVE) --version 2>/dev/null || echo "GTKWave: not available"

# Lint check (compile only, no simulation)
.PHONY: lint
lint:
	@echo "Running lint check (compile only)..."
	$(IVERILOG) $(IVERILOG_FLAGS) -o /dev/null $(RTL_SRCS) $(TB_SRCS)
	@echo "Lint check passed"

# Help
.PHONY: help
help:
	@echo "ALU 4-bit Simulation Makefile"
	@echo ""
	@echo "Targets:"
	@echo "  all         - Run simulation (default)"
	@echo "  compile     - Compile design only"
	@echo "  sim         - Compile and run simulation"
	@echo "  sim-check   - Compile, run simulation, check exit code"
	@echo "  report      - Run full flow with report generation"
	@echo "  wave        - Open waveform in GTKWave (background)"
	@echo "  wave-wait   - Open waveform in GTKWave (blocking)"
	@echo "  clean       - Remove build artifacts"
	@echo "  distclean   - Remove all generated files and directories"
	@echo "  version     - Show tool versions"
	@echo "  lint        - Compile-only syntax check"
	@echo "  help        - Show this help"

# Ensure directories exist
$(SIM_DIR) $(WAVES_DIR) $(RESULTS_DIR):
	@mkdir -p $@
