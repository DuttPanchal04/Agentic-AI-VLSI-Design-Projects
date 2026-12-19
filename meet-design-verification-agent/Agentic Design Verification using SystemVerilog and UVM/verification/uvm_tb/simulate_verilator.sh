#!/bin/bash
###############################################################################
# Verilator Simulation Script for RR Arbiter UVM Testbench
# Compatible with Verilator 5.052 + UVM 2020-3.2
# Author: Verification Engineer Agent
###############################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
VERILATOR_VERSION="5.052"
UVM_VERSION="2020-3.2"
TOP_MODULE="rr_arbiter_top"
TEST_NAME="rr_arbiter_single_client_0_test"
BUILD_DIR="obj_dir"
SIM_EXE="V${TOP_MODULE}"

# Paths (adjust UVM_HOME if needed)
UVM_HOME="${UVM_HOME:-/usr/local/uvm-2020-3.2}"
if [ ! -d "$UVM_HOME" ]; then
    # Try common locations
    for path in \
        "/usr/local/uvm-2020-3.2" \
        "/opt/uvm-2020-3.2" \
        "$HOME/uvm-2020-3.2" \
        "/tools/uvm-2020-3.2"; do
        if [ -d "$path" ]; then
            UVM_HOME="$path"
            break
        fi
    done
fi

echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}  Verilator UVM Simulation for RR Arbiter${NC}"
echo -e "${BLUE}============================================================${NC}"
echo -e "Verilator version: ${VERILATOR_VERSION}"
echo -e "UVM version:       ${UVM_VERSION}"
echo -e "UVM_HOME:          ${UVM_HOME}"
echo -e "Top module:        ${TOP_MODULE}"
echo -e "Test name:         ${TEST_NAME}"
echo -e "Build dir:         ${BUILD_DIR}"
echo -e "${BLUE}============================================================${NC}"

# Check UVM installation
if [ ! -f "${UVM_HOME}/src/uvm_pkg.sv" ]; then
    echo -e "${RED}ERROR: UVM 2020-3.2 not found at ${UVM_HOME}${NC}"
    echo "Please set UVM_HOME environment variable or install UVM 2020-3.2"
    exit 1
fi

# Check Verilator
VERILATOR_BIN=$(which verilator)
if [ -z "$VERILATOR_BIN" ]; then
    echo -e "${RED}ERROR: verilator not found in PATH${NC}"
    exit 1
fi
VERILATOR_ACTUAL_VERSION=$($VERILATOR_BIN --version | head -1 | awk '{print $2}')
echo -e "Found Verilator: ${VERILATOR_ACTUAL_VERSION} at ${VERILATOR_BIN}"

# Source files
DESIGN_FILES="../design/rtl/rr_arbiter.sv"
UVM_PKG_FILES="${UVM_HOME}/src/uvm_pkg.sv"
TB_FILES="rr_arbiter_if.sv rr_arbiter_pkg.sv rr_arbiter_top.sv"

# Check all files exist
for f in $DESIGN_FILES $TB_FILES; do
    if [ ! -f "$f" ]; then
        echo -e "${RED}ERROR: File not found: $f${NC}"
        exit 1
    fi
done

# Clean previous build
echo -e "${YELLOW}Cleaning previous build...${NC}"
rm -rf ${BUILD_DIR} ${SIM_EXE} waves.vcd

# Create file list for Verilator
FILE_LIST="${BUILD_DIR}/file_list.f"
mkdir -p ${BUILD_DIR}

cat > ${FILE_LIST} << EOF
# UVM Package
${UVM_PKG_FILES}

# Design
${DESIGN_FILES}

# Testbench
rr_arbiter_if.sv
rr_arbiter_pkg.sv
rr_arbiter_top.sv
EOF

echo -e "${YELLOW}Running Verilator compilation...${NC}"

# Verilator command with UVM 2020-3.2 support
verilator \
    --cc \
    --sv \
    --timing \
    --trace \
    --trace-structs \
    --trace-max-array 1024 \
    --trace-max-width 1024 \
    -Wno-UNUSED \
    -Wno-WIDTH \
    -Wno-CASEINCOMPLETE \
    -Wno-UNOPTFLAT \
    -Wno-STMTDLY \
    -Wno-TIMESCALEMOD \
    -Wno-VARHIDDEN \
    -Wno-PINCONNECTEMPTY \
    -Wno-DECLFILENAME \
    --top-module ${TOP_MODULE} \
    -f ${FILE_LIST} \
    -Mdir ${BUILD_DIR} \
    -o ${SIM_EXE} \
    --exe sim_main.cpp \
    -CFLAGS "-I${UVM_HOME}/src -DVL_USER_FINISH -std=c++17" \
    -LDFLAGS "-L${UVM_HOME}/lib -luvm"

echo -e "${GREEN}Verilator compilation successful!${NC}"

# Build the simulation executable
echo -e "${YELLOW}Building simulation executable...${NC}"
cd ${BUILD_DIR}
make -j$(nproc) -f V${TOP_MODULE}.mk V${TOP_MODULE}
cd ..

if [ -f "${BUILD_DIR}/${SIM_EXE}" ]; then
    echo -e "${GREEN}Build successful! Executable: ${BUILD_DIR}/${SIM_EXE}${NC}"
else
    echo -e "${RED}ERROR: Build failed - executable not found${NC}"
    exit 1
fi

# Run simulation
echo -e "${YELLOW}Running simulation with test: ${TEST_NAME}${NC}"
echo -e "${BLUE}============================================================${NC}"

${BUILD_DIR}/${SIM_EXE} +UVM_TESTNAME=${TEST_NAME} +UVM_VERBOSITY=UVM_MEDIUM

SIM_EXIT_CODE=$?

echo -e "${BLUE}============================================================${NC}"
if [ $SIM_EXIT_CODE -eq 0 ]; then
    echo -e "${GREEN}Simulation completed successfully!${NC}"
else
    echo -e "${RED}Simulation failed with exit code: ${SIM_EXIT_CODE}${NC}"
fi

# Check for VCD
if [ -f "waves.vcd" ]; then
    VCD_SIZE=$(ls -lh waves.vcd | awk '{print $5}')
    echo -e "Waveform generated: waves.vcd (${VCD_SIZE})"
fi

exit $SIM_EXIT_CODE