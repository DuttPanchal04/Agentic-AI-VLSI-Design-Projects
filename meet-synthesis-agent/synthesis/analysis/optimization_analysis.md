# Yosys Optimization Analysis

## Synthesis Flow Stages

```
read_verilog → hierarchy → proc → opt → memory → opt → synth → abc → opt → write_verilog
```

## Stage-by-Stage Analysis

### 1. PROC Pass (Process Conversion)
Converts `always` blocks to netlists of multiplexers and flip-flops.

**Key transformations:**
- `always_comb` blocks → combinational mux trees
- `always_ff` blocks → async DFFs (`$_DFF_PN0_`)
- Case statements → priority mux trees
- Full-case detection: 2 cases marked as full_case

**Latch check**: No latches inferred (all combinational processes fully specified)

### 2. OPT Pass (Optimization)
Multiple optimization sub-passes run iteratively until convergence.

#### OPT_EXPR (Constant Folding)
- Folds constant expressions
- Propagates constants through logic
- Upper 24 bits of reg_rdata/reg_wdata folded to 0

#### OPT_MERGE (Identical Cell Merging)
- Merges structurally identical cells
- Initial pass: 1 cell merged
- Post-ABC pass: 5 cells merged

#### OPT_MUXTREE (Mux Tree Optimization)
- Analyzes multiplexer trees for dead branches
- No dead branches found in this design (all paths reachable)

#### OPT_REDUCE (Reduce Input Consolidation)
- Consolidates inputs to $reduce_or, $reduce_and cells
- IRQ output OR tree optimized: 8-input OR → AOI/OAI structure

#### OPT_CLEAN (Unused Cell/Wire Removal)
- Removes dangling wires and unused cells
- 19 wires removed initially, 38 after ABC, 97 after final clean

### 3. MEMORY Pass
- No memories detected (no arrays with synchronous read/write)
- All registers mapped to discrete flip-flops

### 4. SYNTH Pass (Technology Mapping Preparation)
- Maps design to generic cells (`$_AND_`, `$_OR_`, `$_AOI3_`, etc.)
- Runs full optimization loop again on mapped netlist

### 5. ABC Pass (Technology Mapping)
Uses Berkeley ABC for logic optimization and technology mapping.

**ABC Script** (default for generic flow):
```
strash → dretime → retime → map → write_blif
```

**Results:**
- Input: 130 gates, 169 wires, 37 inputs, 25 outputs
- Output: 87 ABC-mapped generic cells (not library-specific standard cells)
- Retiming: No sequential optimization (no multi-cycle paths)
- Mapping: Generic `stdcells.genlib` (17 gate types)

## Optimization Effectiveness

| Metric | Pre-OPT | Post-OPT | Post-ABC | Improvement |
|--------|---------|----------|----------|-------------|
| Cell count (internal) | ~120 | 103 | N/A | 14% |
| Gate count (std cells) | N/A | N/A | 87 | - |
| Flip-flops | 16 | 16 | 16 | - |
| Wires | ~200 | 176 | - | - |
| Unused wires removed | - | 19+38+97 | - | - |

## Key Optimization Observations

### 1. Constant Propagation (High Impact)
- `reg_wdata[31:8]` and `reg_rdata[31:8]` are constant 0
- Yosys propagates these constants through entire datapath
- Eliminates 24-bit wide muxes for upper bits
- Reduces address decode complexity

### 2. Address Decode Simplification
- Only 2 address bits used effectively (`reg_addr[1:0]`)
- `reg_addr[3:2]` only used for ICR/ISR decode
- Yosys reduces address compare logic

### 3. Register Read Mux Optimization
- 4-to-1 mux for register read
- ICR reads as 0, default reads as 0
- Upper bits hardwired to 0
- Mux tree collapsed to simple AND-OR logic

### 4. IRQ Output Tree
- 8-input OR reduction: `|(ipr_reg & ier_reg)`
- Mapped to balanced AOI4/OAI4 tree
- Logic depth: ~3-4 gate levels

### 5. Per-Source Logic Sharing
Each interrupt source has identical logic structure:
```
ipr_next[i] = ier[i] & ~(~(write_icr & reg_wdata[i]) & (src[i] | ipr[i]))
```
Yosys recognizes this pattern and shares sub-expressions where possible.

## ABC Mapping Details

### Generic Library (`stdcells.genlib`)
```
GATE  INV     1  Y=!A;
GATE  BUF     1  Y=A;
GATE  AND2    2  Y=A*B;
GATE  OR2     2  Y=A+B;
GATE  NAND2   2  Y=!(A*B);
GATE  NOR2    2  Y=!(A+B);
GATE  XOR2    2  Y=A^B;
GATE  XNOR2   2  Y=!(A^B);
GATE  MUX2    3  Y=S?B:A;
GATE  AOI21   3  Y=!(A*B+C);
GATE  AOI22   4  Y=!(A*B+C*D);
GATE  OAI21   3  Y=!( (A+B)*C );
GATE  OAI22   4  Y=!( (A+B)*(C+D) );
GATE  FA1     3  CO=AB+CI(A+B); S=A^B^CI;
GATE  HA1     2  CO=A*B; S=A^B;
```

### Mapping Results
| Yosys Cell | ABC Mapping |
|------------|-------------|
| `$_AND_` | AND2 |
| `$_OR_` | OR2 |
| `$_NOT_` | INV |
| `$_NAND_` | NAND2 |
| `$_NOR_` | NOR2 |
| `$_MUX_` | MUX2 |
| `$_AOI3_` | AOI21 + INV |
| `$_AOI4_` | AOI22 |
| `$_OAI3_` | OAI21 |
| `$_OAI4_` | OAI22 |
| `$_ANDNOT_` | AND2 + INV |
| `$_ORNOT_` | OR2 + INV |
| `$_DFF_PN0_` | Not mapped (sequential) |

## Missed Optimization Opportunities

### 1. No Retiming Benefit
- Design has no long combinational paths between FFs
- All logic is single-cycle
- Retiming (`dretime`, `retime`) found no opportunities

### 2. No Resource Sharing
- Per-source logic is identical but not shared
- Could share clear logic across sources
- But sharing would create long wires, not beneficial for 8 sources

### 3. No FSM Optimization
- No state machines in this design
- FSM passes run but find nothing

### 4. No Memory Inference
- Registers are discrete, not array-based
- Could use register file but 8x32 is small

## Recommended RTL Improvements for Better QoR

### 1. Explicit Priority Encoding
```systemverilog
// Current: flat OR tree for IRQ
// Better: priority encoder for highest-priority interrupt
```

### 2. Register File for IER/IPR
```systemverilog
// Current: discrete registers
// Better: reg [7:0] ier_reg, ipr_reg; // already optimal for 8 bits
```

### 3. Address Decode as Case
```systemverilog
// Current: if/else chain
// Better: unique case (reg_addr) ... endcase
// Already implemented in Verilog-2001 version
```

## Synthesis Time Breakdown

| Stage | Time | % |
|-------|------|---|
| read_verilog | ~0.01s | 3% |
| hierarchy | ~0.01s | 3% |
| proc | ~0.05s | 15% |
| opt (first) | ~0.05s | 15% |
| memory | ~0.01s | 3% |
| opt (second) | ~0.03s | 9% |
| synth | ~0.08s | 24% |
| abc | ~0.08s | 24% |
| opt (final) | ~0.02s | 6% |
| write_verilog | ~0.01s | 3% |
| **Total** | **~0.35s** | **100%** |

## Conclusion

The Yosys generic synthesis flow successfully synthesized the interrupt controller with:
- **Clean synthesis**: No latches, no combinational loops, full reset coverage
- **Effective optimization**: 14% cell reduction through constant folding and merging
- **Optimal register mapping**: 16 FFs with async reset
- **Shallow logic**: IRQ path ~4 gate levels
- **Technology-independent**: Results portable to any standard cell library

The design is well-suited for ASIC/FPGA implementation with minor constraint-driven optimizations (timing, area) for specific targets.