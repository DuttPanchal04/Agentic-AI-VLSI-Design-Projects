# Verilog Design Verification Example: 4-bit ALU

This project demonstrates a complete AI agent workflow for RTL design and verification using open-source EDA tools:

**AI Agent → RTL Design → Testbench Generation → EDA Tool Execution → Simulation Results → Waveform Inspection → Debugging → Final Report**

## Project Overview

- **Design:** 4-bit combinational Arithmetic Logic Unit (ALU) in Verilog-2001
- **Verification:** Self-checking testbench with 46 test cases
- **Tools:** Icarus Verilog (compilation/simulation), GTKWave (waveform viewing)
- **Platform:** Linux/Ubuntu or Ubuntu WSL

## Project Structure

```
verilog-design-verification-example/
├── rtl/
│   └── alu_4bit.v          # RTL design
├── tb/
│   └── tb_alu_4bit.v       # Self-checking testbench
├── sim/
│   ├── run_sim.sh          # Simulation script
│   └── Makefile            # Build automation
├── waves/
│   └── alu_4bit.vcd        # Generated waveform
├── results/
│   └── simulation_report.md # Simulation report
└── README.md               # This file
```

## ALU Specification

### Inputs
- `i_A[3:0]` - Operand A
- `i_B[3:0]` - Operand B
- `i_opcode[2:0]` - Operation selector

### Outputs
- `o_result[3:0]` - Operation result
- `o_carry` - Carry/borrow flag
- `o_zero` - Zero flag (asserted when result is zero)

### Operations

| Opcode | Operation | Description |
|--------|-----------|-------------|
| 000 | ADD | A + B (with carry) |
| 001 | SUB | A - B (unsigned, modulo 16) |
| 010 | AND | A & B (bitwise) |
| 011 | OR | A \| B (bitwise) |
| 100 | XOR | A ^ B (bitwise) |
| 101 | NOT | ~A (bitwise NOT of A) |
| 110 | SHL | A << 1 (logical shift left) |
| 111 | SHR | A >> 1 (logical shift right) |

## Prerequisites

Install the required tools on Ubuntu/WSL:

```bash
sudo apt-get update
sudo apt-get install iverilog gtkwave
```

Verify installation:
```bash
iverilog -V
vvp -V
gtkwave --version
```

## Quick Start

### Using the Simulation Script (Recommended)

```bash
cd sim
chmod +x run_sim.sh
./run_sim.sh
```

This will:
1. Check for required tools
2. Compile the design with Icarus Verilog
3. Run the simulation
4. Generate a VCD waveform file
5. Create a detailed simulation report
6. Launch GTKWave for waveform inspection (if available)

### Using Makefile

```bash
cd sim
make              # Compile and run simulation
make sim          # Same as above
make compile      # Compile only
make wave         # Open waveform in GTKWave (background)
make wave-wait    # Open waveform in GTKWave (blocking)
make clean        # Remove build artifacts
make lint         # Syntax check only
make help         # Show all targets
```

### Manual Commands

```bash
# From project root
iverilog -g2005 -o sim/alu_sim rtl/alu_4bit.v tb/tb_alu_4bit.v
vvp sim/alu_sim
gtkwave waves/alu_4bit.vcd
```

## Expected Output

### Successful Simulation
```
============================================
TEST SUMMARY
============================================
Total Tests:  46
Passed:       46
Failed:       0

*** ALL TESTS PASSED ***
Simulation Status: SUCCESS
============================================
```

### Test Coverage (46 tests)
- **Addition (7 tests):** No carry, with carry, zero operands
- **Subtraction (7 tests):** A>B, A=B, A<B (modulo 16)
- **AND (4 tests):** Various bit patterns
- **OR (4 tests):** Various bit patterns
- **XOR (4 tests):** Various bit patterns
- **NOT (4 tests):** Various inputs
- **SHL (4 tests):** Shift left with zero detection
- **SHR (4 tests):** Shift right with zero detection
- **Boundary Cases (6 tests):** Max/min values, power-of-2 boundaries
- **Default Case (1 test):** Invalid opcode handling

## Waveform Inspection

The simulation generates `waves/alu_4bit.vcd` which can be opened with GTKWave:

```bash
gtkwave waves/alu_4bit.vcd
```

### Signals to Observe
- `A[3:0]` - Operand A
- `B[3:0]` - Operand B
- `opcode[2:0]` - Operation selector
- `result[3:0]` - ALU result
- `carry` - Carry/borrow flag
- `zero` - Zero flag

### GTKWave Tips
1. Use the signal search (Ctrl+F) to find signals quickly
2. Zoom in/out with mouse wheel or toolbar buttons
3. Use markers (M1, M2) to measure time differences
4. Right-click signals to change radix (Binary, Hex, Decimal)
5. Save layout with File → Write Save File for future sessions

## Simulation Report

The detailed simulation report is generated at `results/simulation_report.md` and includes:
- Tool versions used
- Compilation and simulation commands
- Test statistics (total/passed/failed)
- Waveform file location and size
- Verification coverage summary
- Limitations and conclusions

## AI Agent Workflow Documentation

This project demonstrates the following automated workflow:

1. **Read Design Specification** - Parsed ALU requirements from natural language
2. **Generated Verilog RTL** - Created synthesizable `alu_4bit.v` following clean-rtl practices:
   - Proper module structure with header comments
   - Named localparams for opcodes
   - Default assignments to prevent latches
   - Complete case statements with default
   - Intermediate signals for readability
3. **Generated Self-Checking Testbench** - Created `tb_alu_4bit.v` with:
   - Reference model for expected results (independent of DUT)
   - Parameterized test tasks
   - Comprehensive test coverage (46 tests)
   - Pass/fail tracking with detailed reporting
   - VCD waveform generation
4. **Invoked Icarus Verilog** - Compiled with `-g2005` flag for Verilog-2001
5. **Executed Simulation** - Ran with `vvp` runtime
6. **Read Simulation Logs** - Parsed output for test statistics
7. **Generated VCD Waveform** - Captured all signal transitions
8. **Used GTKWave** - Launched for interactive waveform inspection
9. **Produced Final Report** - Documented results in Markdown

### Key Design Decisions (from clean-rtl skill)
- Used `localparam` for opcode definitions (no magic numbers)
- Default assignments at top of `always @(*)` block prevent latches
- Complete `case` statement with explicit `default` case
- Output ports declared as `reg` for procedural assignment
- Intermediate signals (`add_sub_result`, `logic_result`, `shift_result`) declared as `reg`
- Active-low reset not needed (combinational only)
- Clear comments explaining each operation

### Verification Approach (from waveform-debugging skill)
- Self-checking testbench with independent reference model
- Task-based test application for reuse
- `$display` for pass/fail reporting
- `$fatal` on test failure for CI integration
- Waveform dumping scoped to testbench hierarchy
- Comprehensive boundary value testing

## Limitations

- GTKWave requires graphical environment (works in WSLg, native Linux, or with X11 forwarding)
- In headless environments, VCD file is preserved for manual inspection
- Verilog-2001 only (no SystemVerilog features used)
- Combinational design only (no sequential elements)
- Single-file design (no hierarchy)

## Extending the Project

To add more features:
1. Add sequential logic (registers, state machines) following `fsm-design` skill
2. Add clock domain crossing following `clock-domain-crossing` skill
3. Add formal verification properties following `formal-verification` skill
4. Scale to larger datapaths using parameterized modules
5. Add synthesis constraints following `synthesis-guidelines` skill

## License

This example project is for educational and demonstration purposes.

---

**Generated as part of AI Agent RTL Design and Simulation Demo**