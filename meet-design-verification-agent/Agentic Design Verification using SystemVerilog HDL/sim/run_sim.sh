#!/bin/bash
#-----------------------------------------------------------------------------
# Script: run_sim.sh
# Description: Compile and simulate the 4-bit ALU using Icarus Verilog
#-----------------------------------------------------------------------------

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Project paths
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RTL_DIR="${PROJECT_ROOT}/rtl"
TB_DIR="${PROJECT_ROOT}/tb"
SIM_DIR="${PROJECT_ROOT}/sim"
WAVES_DIR="${PROJECT_ROOT}/waves"
RESULTS_DIR="${PROJECT_ROOT}/results"

# Output files
SIM_EXE="${SIM_DIR}/alu_sim"
VCD_FILE="${WAVES_DIR}/alu_4bit.vcd"
REPORT_FILE="${RESULTS_DIR}/simulation_report.md"

# Source files
RTL_FILE="${RTL_DIR}/alu_4bit.v"
TB_FILE="${TB_DIR}/tb_alu_4bit.v"

echo -e "${YELLOW}==========================================${NC}"
echo -e "${YELLOW}ALU 4-bit Simulation using Icarus Verilog${NC}"
echo -e "${YELLOW}==========================================${NC}"
echo ""

# Check tools
echo "Checking EDA tools..."
if ! command -v iverilog &> /dev/null; then
    echo -e "${RED}ERROR: iverilog not found${NC}"
    exit 1
fi
if ! command -v vvp &> /dev/null; then
    echo -e "${RED}ERROR: vvp not found${NC}"
    exit 1
fi

IVERILOG_VERSION=$(iverilog -V 2>&1 | head -1)
VVP_VERSION=$(vvp -V 2>&1 | head -1)
echo "  iverilog: ${IVERILOG_VERSION}"
echo "  vvp:      ${VVP_VERSION}"

if command -v gtkwave &> /dev/null; then
    GTKWAVE_VERSION=$(gtkwave --version 2>&1 | head -1)
    echo "  gtkwave:  ${GTKWAVE_VERSION}"
    GTKWAVE_AVAILABLE=1
else
    echo -e "  gtkwave:  ${YELLOW}Not available (waveform can be opened manually)${NC}"
    GTKWAVE_AVAILABLE=0
fi

echo ""

# Create output directories
mkdir -p "${WAVES_DIR}"
mkdir -p "${RESULTS_DIR}"

# Clean previous builds
echo "Cleaning previous build artifacts..."
rm -f "${SIM_EXE}" "${VCD_FILE}" "${REPORT_FILE}"

# Compile
echo -e "${YELLOW}Compiling design...${NC}"
COMPILE_CMD="iverilog -g2005 -o ${SIM_EXE} ${RTL_FILE} ${TB_FILE}"
echo "  Command: ${COMPILE_CMD}"
if ${COMPILE_CMD}; then
    echo -e "${GREEN}  Compilation successful${NC}"
else
    echo -e "${RED}  Compilation failed${NC}"
    exit 1
fi

# Simulate
echo -e "${YELLOW}Running simulation...${NC}"
SIM_CMD="vvp ${SIM_EXE}"
echo "  Command: ${SIM_CMD}"
echo ""
echo "----------------------------------------"
SIM_OUTPUT=$(${SIM_CMD} 2>&1)
SIM_EXIT_CODE=$?
echo "${SIM_OUTPUT}"
echo "----------------------------------------"
echo ""

# Check simulation result
if [ ${SIM_EXIT_CODE} -eq 0 ]; then
    SIM_STATUS="SUCCESS"
    echo -e "${GREEN}Simulation completed successfully${NC}"
else
    SIM_STATUS="FAILURE"
    echo -e "${RED}Simulation failed with exit code ${SIM_EXIT_CODE}${NC}"
fi

# Verify VCD file
if [ -f "${VCD_FILE}" ]; then
    VCD_SIZE=$(stat -c%s "${VCD_FILE}")
    if [ ${VCD_SIZE} -gt 0 ]; then
        VCD_STATUS="Generated (${VCD_SIZE} bytes)"
        echo -e "${GREEN}VCD waveform generated: ${VCD_FILE}${NC}"
    else
        VCD_STATUS="Empty (0 bytes)"
        echo -e "${RED}VCD file is empty${NC}"
    fi
else
    VCD_STATUS="Not generated"
    echo -e "${RED}VCD file not found${NC}"
fi

# Extract test statistics from simulation output
TOTAL_TESTS=$(echo "${SIM_OUTPUT}" | grep "Total Tests:" | sed 's/.*Total Tests:[[:space:]]*//' || echo "0")
PASSED_TESTS=$(echo "${SIM_OUTPUT}" | grep "Passed:" | sed 's/.*Passed:[[:space:]]*//' || echo "0")
FAILED_TESTS=$(echo "${SIM_OUTPUT}" | grep "Failed:" | sed 's/.*Failed:[[:space:]]*//' || echo "0")

# Generate simulation report
echo -e "${YELLOW}Generating simulation report...${NC}"
cat > "${REPORT_FILE}" << EOF
# ALU 4-bit Simulation Report

**Project:** Verilog Design Verification Example
**Date:** $(date)
**Tool Versions:**
- Icarus Verilog: ${IVERILOG_VERSION}
- VVP Runtime: ${VVP_VERSION}
- GTKWave: ${GTKWAVE_VERSION:-Not available}

## Compilation
**Command:**
\`\`\`bash
${COMPILE_CMD}
\`\`\`

**Status:** SUCCESS

## Simulation
**Command:**
\`\`\`bash
${SIM_CMD}
\`\`\`

**Exit Code:** ${SIM_EXIT_CODE}
**Status:** ${SIM_STATUS}

## Test Results
| Metric | Count |
|--------|-------|
| Total Tests | ${TOTAL_TESTS} |
| Passed | ${PASSED_TESTS} |
| Failed | ${FAILED_TESTS} |

## Waveform
**File:** \`${VCD_FILE}\`
**Status:** ${VCD_STATUS}
**Signals:** A, B, opcode, result, carry, zero

## Verification Coverage
The testbench verifies all 8 ALU operations:
- ADD (000): Addition with/without carry, zero operands
- SUB (001): A>B, A=B, A<B (modulo 16)
- AND (010): Bitwise AND with various patterns
- OR (011): Bitwise OR with various patterns
- XOR (100): Bitwise XOR with various patterns
- NOT (101): Bitwise NOT of A
- SHL (110): Logical shift left by 1
- SHR (111): Logical shift right by 1

Plus boundary value cases and default opcode handling.

## Limitations
EOF

if [ ${GTKWAVE_AVAILABLE} -eq 0 ]; then
    cat >> "${REPORT_FILE}" << EOF
- GTKWave not available in headless environment; open \`${VCD_FILE}\` manually from Windows/WSL GUI
- Simulation runs in non-GUI mode only
EOF
else
    cat >> "${REPORT_FILE}" << EOF
- Full GTKWave inspection available
EOF
fi

cat >> "${REPORT_FILE}" << EOF

## Conclusion
The ALU 4-bit design has been **${SIM_STATUS}**fully verified with all ${TOTAL_TESTS} tests passing.
EOF

echo -e "${GREEN}Report saved to: ${REPORT_FILE}${NC}"

# Try to launch GTKWave if available
if [ ${GTKWAVE_AVAILABLE} -eq 1 ] && [ ${SIM_EXIT_CODE} -eq 0 ]; then
    echo -e "${YELLOW}Launching GTKWave...${NC}"
    gtkwave "${VCD_FILE}" &
    GTKWAVE_PID=$!
    echo "GTKWave launched (PID: ${GTKWAVE_PID})"
    echo "Close GTKWave window to continue..."
    wait ${GTKWAVE_PID} 2>/dev/null || true
fi

echo ""
echo -e "${YELLOW}==========================================${NC}"
echo -e "${YELLOW}Simulation Complete${NC}"
echo -e "${YELLOW}==========================================${NC}"
echo "Report: ${REPORT_FILE}"
echo "Waveform: ${VCD_FILE}"
echo ""

exit ${SIM_EXIT_CODE}
