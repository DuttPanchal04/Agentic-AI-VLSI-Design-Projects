# Synthesis Flow Documentation

## Overview

This document describes the Yosys-based synthesis flow used to synthesize the `interrupt_controller` RTL to a generic gate-level netlist.

---

## Tool Versions

| Tool | Version | Purpose |
|------|---------|---------|
| Yosys | 0.9 (git sha1 1979e0b) | RTL synthesis, optimization, tech mapping |
| ABC | Included in Yosys | Logic optimization, technology mapping |
| Verilator | 5.052 | Pre-synthesis linting |
| Icarus Verilog | 11.0 | RTL compilation, functional verification |

---

## Synthesis Script: `synthesis/yosys/synthesis.ys`

```tcl
# Read RTL (Verilog-2001 compatible version)
read_verilog interrupt_controller_synth.v

# Set top module
hierarchy -check -top interrupt_controller

# Convert processes to netlists
proc; opt; memory; opt

# Technology-independent synthesis
synth -top interrupt_controller

# Optimization
opt_clean

# Statistics
stat -top interrupt_controller

# Write synthesized netlist
write_verilog synthesized_netlist.v

# Generate schematic (DOT format)
show -prefix interrupt_controller -format dot -long
```

---

## Flow Stages Detail

### 1. `read_verilog`
- Parses Verilog-2001 frontend
- Generates RTLIL (Register Transfer Level Intermediate Language)
- **Input**: `interrupt_controller_synth.v`
- **Output**: RTLIL module `interrupt_controller`

### 2. `hierarchy -check -top`
- Sets top module
- Removes unused modules
- Checks for missing modules

### 3. `proc`
Converts behavioral processes (`always` blocks) to structural netlists:
- `proc_clean`: Removes empty switches
- `proc_rmdead`: Removes dead branches, marks full_case
- `proc_init`: Extracts init attributes
- `proc_arst`: Detects async resets (found `rst_n` on 2 registers)
- `proc_mux`: Converts decision trees to multiplexers
- `proc_dlatch`: Checks for latches (none inferred)
- `proc_dff`: Converts to DFFs (created 2× 8-bit `$_DFF_PN0_`)
- `proc_clean`: Final cleanup

### 4. `opt` (First Pass)
Iterative optimizations:
- `opt_expr`: Constant folding
- `opt_merge`: Merge identical cells
- `opt_muxtree`: Mux tree optimization
- `opt_reduce`: Reduce input consolidation
- `opt_clean`: Remove unused cells/wires
- Runs until convergence

### 5. `memory`
- No memories detected (all registers are discrete FFs)
- Passes through unchanged

### 6. `opt` (Second Pass)
- Additional optimization after memory pass

### 7. `synth`
Technology-independent synthesis:
- Maps to generic cells (`$_AND_`, `$_OR_`, `$_AOI3_`, etc.)
- Runs full optimization loop again
- Checks for problems (`check` pass)

### 8. `abc`
Berkeley ABC for logic optimization and technology mapping:

**ABC Script** (default):
```
strash → dretime → retime → map → write_blif
```

**Mapping Target**: Generic `stdcells.genlib` (17 gate types)

**Results**:
- Input: 130 gates, 169 wires, 37 inputs, 25 outputs
- Output: 87 ABC-mapped generic cells (not library-specific standard cells)
- Retiming: No opportunities (single-cycle paths only)

### 9. `opt` (Post-ABC)
- Final optimization after technology mapping
- `wreduce`: Word size reduction (address bus optimized)
- `peephole`: Peephole optimizations

### 10. `stat`
Prints statistics:
- Wire/cell counts
- Cell type breakdown

### 11. `write_verilog`
Writes gate-level netlist: `synthesized_netlist.v`

### 12. `show`
Generates Graphviz DOT file for visualization

---

## Netlist Characteristics

### Structural Properties
| Property | Value |
|----------|-------|
| Modules | 1 (flattened) |
| Flip-Flops | 16 (`$_DFF_PN0_`) |
| Combinational Cells | 87 (generic) / 103 (internal) |
| Primary Inputs | 37 |
| Primary Outputs | 25 |
| Internal Signals | 107 |

### Cell Type Breakdown (Post-ABC)
| Gate | Count | Function |
|------|-------|----------|
| AND / ANDNOT | 19 | Enable gating, clear logic |
| AOI3 / AOI4 | 16 | IRQ/pending logic |
| OAI3 / OAI4 | 9 | Clear logic |
| MUX | 8 | Register input selection |
| OR / ORNOT | 17 | IRQ tree, address decode |
| NAND / NOR | 8 | Inverted logic |
| NOT | 10 | Inverters |

### Reset Style
- **Type**: Asynchronous active-low
- **Cells**: `$_DFF_PN0_` (positive-edge clock, negative-level async reset)
- **Coverage**: 100% (16/16 registers)

---

## Verification of Synthesis

### 1. Yosys CHECK Pass
```
checking module interrupt_controller..
found and reported 0 problems
```

### 2. Latch Inference
```
No latch inferred for signal `\interrupt_controller.\reg_rdata'...
No latch inferred for signal `\interrupt_controller.\ipr_next'...
No latch inferred for signal `\interrupt_controller.\enabled_pending'...
No latch inferred for signal `\interrupt_controller.\clear_mask'...
No latch inferred for signal `\interrupt_controller.\write_ier'...
No latch inferred for signal `\interrupt_controller.\write_icr'...
```

### 3. Formal Equivalence (Recommended)
```bash
# Using Yosys for equivalence checking
yosys -p "
  read_verilog ../../rtl/interrupt_controller_synth.v
  read_verilog synthesized_netlist.v
  hierarchy -top interrupt_controller
  equiv_make -gold interrupt_controller -gate interrupt_controller
  equiv_simple
  equiv_status
"
```

---

## Target Technology Adaptation

### For ASIC (e.g., sky130, GF180)
```tcl
# Replace generic synth with technology-specific
synth -top interrupt_controller -abc9 -liberty sky130_fd_sc_hd__tt_025C_1v80.lib
```

### For FPGA (e.g., Xilinx 7-series)
```tcl
# Use FPGA-specific flow
synth_xilinx -top interrupt_controller -family xc7 -part xc7a35ticsg324-1L
```

### For Timing-Driven Synthesis
```tcl
# Add timing constraints before synth
read_verilog -formal ../../rtl/interrupt_controller_synth.v
# ... or use SDC
read_sdc constraints.sdc
synth -top interrupt_controller
```

---

## Reproducibility

### Exact Commands
```bash
cd /home/duttpanchal04/vlsi_ai_agent_work/meet-synthesis-agent/synthesis/yosys
yosys -s synthesis.ys 2>&1 | tee synthesis.log
```

### Inputs
- `interrupt_controller_synth.v` (Verilog-2001)
- `synthesis.ys` (script)

### Outputs
- `synthesized_netlist.v` (gate-level Verilog)
- `synthesis.log` (full log)
- `interrupt_controller.dot` (schematic)
- Statistics printed to stdout

---

## Known Limitations

| Limitation | Impact | Workaround |
|------------|--------|------------|
| Generic cells only | No physical area/timing | Map to target library |
| No timing constraints | Cannot verify Fmax | Add SDC before synth |
| No power analysis | Cannot estimate power | Use activity file + power tools |
| Yosys 0.9 SV limited | Need Verilog-2001 version | Maintain dual RTL versions |
| No clock gating | Missed power savings | Add manually or use `synth -gated` |

---

## Integration with VLSI Agent Kit

The synthesis workflow follows the `/synthesize` workflow from the VLSI Agent Kit:

```markdown
# /synthesize workflow resources:
- Lead agent: synthesis-engineer
- Required skills: synthesis-guidelines, timing-constraints
- Tool flow: Yosys + ABC (generic) or vendor tools
```

The `synthesis-guidelines` skill was referenced for:
- Reset coding style (async active-low)
- Latch prevention (default assignments)
- Combinational loop avoidance
- Synthesis-friendly RTL patterns

---

## Future Enhancements

1. **Add SDC constraints** for timing-driven synthesis
2. **Target specific PDK** (sky130, GF180, etc.)
3. **Add clock gating** for IPR register (activity-based)
4. **Formal equivalence check** RTL vs netlist
5. **Power analysis** with switching activity
6. **Physical implementation** (place & route)