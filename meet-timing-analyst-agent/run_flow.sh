#!/bin/bash
# run_flow.sh — Run complete EDA flow for a single RTL candidate
# Usage: ./run_flow.sh <rtl_file> <top_module> <candidate_name>
#
# Steps:
#   1. Verilator lint
#   2. Icarus functional simulation
#   3. Yosys synthesis + SKY130 HD tech mapping
#   4. OpenSTA timing analysis @ 4 ns

set -e

RTL_FILE="$1"
TOP_MODULE="$2"
CANDIDATE="$3"

BASE_DIR="/home/duttpanchal04/vlsi_ai_agent_work/linkedin_vlsi_agents/meet-timing-analyst-agent"
ITER_DIR="$BASE_DIR/reports/iteration_2"

LINT_LOG="$ITER_DIR/${CANDIDATE}_lint.log"
SIM_LOG="$ITER_DIR/${CANDIDATE}_sim.log"
SYNTH_LOG="$ITER_DIR/${CANDIDATE}_synth.log"
NETLIST="$ITER_DIR/${CANDIDATE}_netlist_mapped.v"
STA_LOG="$ITER_DIR/${CANDIDATE}_sta.log"

echo "=== FLOW FOR CANDIDATE: $CANDIDATE ==="
echo "RTL: $RTL_FILE"
echo "Top: $TOP_MODULE"

#--------------------------------------------------------------
# Step 1: Verilator lint
#--------------------------------------------------------------
echo "[1/4] Verilator lint..."
verilator --lint-only -Wall "$RTL_FILE" > "$LINT_LOG" 2>&1
LINT_EXIT=$?
if [ $LINT_EXIT -eq 0 ]; then
    echo "  Lint: CLEAN (exit 0)"
else
    echo "  Lint: FAILED (exit $LINT_EXIT)"
fi

#--------------------------------------------------------------
# Step 2: Icarus functional simulation
#--------------------------------------------------------------
echo "[2/4] Icarus functional simulation..."
TB_FILE="$BASE_DIR/validation/testbench/tb_alu_optimized.v"
SIM_BIN="$ITER_DIR/${CANDIDATE}_tb"

# Create a candidate-specific testbench that instantiates the right module
sed "s/alu_optimized/$TOP_MODULE/g" "$TB_FILE" > "$ITER_DIR/tb_${CANDIDATE}.v"

iverilog -g2005-sv -o "$SIM_BIN" "$ITER_DIR/tb_${CANDIDATE}.v" "$RTL_FILE" > "$SIM_LOG" 2>&1
COMPILE_EXIT=$?
if [ $COMPILE_EXIT -ne 0 ]; then
    echo "  Compile: FAILED (exit $COMPILE_EXIT)"
    cat "$SIM_LOG"
    exit 1
fi

"$SIM_BIN" >> "$SIM_LOG" 2>&1
SIM_EXIT=$?
if [ $SIM_EXIT -eq 0 ]; then
    echo "  Sim: PASSED"
else
    echo "  Sim: FAILED (exit $SIM_EXIT)"
fi

#--------------------------------------------------------------
# Step 3: Yosys synthesis + SKY130 HD mapping
#--------------------------------------------------------------
echo "[3/4] Yosys synthesis..."
yosys -p "read_verilog -noautowire $RTL_FILE; hierarchy -top $TOP_MODULE; proc; fsm; opt; memory; techmap; opt -fast; dfflibmap -liberty scripts/sky130_fd_sc_hd__tt_025C_1v80.lib; abc -liberty scripts/sky130_fd_sc_hd__tt_025C_1v80.lib; clean; stat -liberty scripts/sky130_fd_sc_hd__tt_025C_1v80.lib; write_verilog -noexpr $NETLIST" > "$SYNTH_LOG" 2>&1
SYNTH_EXIT=$?
if [ $SYNTH_EXIT -ne 0 ]; then
    echo "  Synthesis: FAILED (exit $SYNTH_EXIT)"
    exit 1
fi
echo "  Synthesis: COMPLETE"

#--------------------------------------------------------------
# Step 4: OpenSTA timing analysis @ 4 ns
#--------------------------------------------------------------
echo "[4/4] OpenSTA STA @ 4 ns..."
CLOCK_PERIOD=4.0 REPORT_DIR="$ITER_DIR" NETLIST="$NETLIST" TOP_MODULE="$TOP_MODULE" sta scripts/timing.tcl > "$STA_LOG" 2>&1
STA_EXIT=$?
if [ $STA_EXIT -ne 0 ]; then
    echo "  STA: FAILED (exit $STA_EXIT)"
    exit 1
fi
echo "  STA: COMPLETE"

echo "=== FLOW DONE: $CANDIDATE ==="
echo "  Lint log: $LINT_LOG"
echo "  Sim log:  $SIM_LOG"
echo "  Synth log: $SYNTH_LOG"
echo "  Netlist:  $NETLIST"
echo "  STA log:  $STA_LOG"
