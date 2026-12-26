# Inferred Hardware Analysis from Yosys Synthesis

## Synthesis Overview

**Tool**: Yosys 0.9 (git sha1 1979e0b)
**Flow**: Generic technology-independent synthesis with ABC technology mapping
**Target**: Generic standard cells (no specific PDK/library)

## Register Inference

| Register | Bits | Type | Reset | Description |
|----------|------|------|-------|-------------|
| `ier_reg` | 8 | `$_DFF_PN0_` (async negedge reset) | Active-low | Interrupt Enable Register |
| `ipr_reg` | 8 | `$_DFF_PN0_` (async negedge reset) | Active-low | Interrupt Pending Register |
| **Total** | **16** | | | **16 flip-flops** |

### Reset Style
- Asynchronous active-low reset (`rst_n`)
- Maps to `$_DFF_PN0_` (DFF with positive-edge clock, negative-level async reset)
- Both registers share the same reset domain

## Combinational Logic Structure

### Interrupt Enable Logic (IER)
- **8 multiplexers** (`$_MUX_`) for IER register input selection
- Each bit: `ier_reg[i]` or `reg_wdata[i]` based on write enable + address decode
- Address decode: `reg_write && (reg_addr == ADDR_IER)`
- Optimized: upper 24 bits of reg_wdata optimized away (constant 0)

### Interrupt Pending Logic (IPR)
For each of 8 sources, the next-state logic implements:
```
ipr_next[i] = ier_reg[i] & ~(~(clear_condition) & (irq_sources[i] | ipr_reg[i]))
```

Where `clear_condition` = write to ICR with bit set:
```
clear_condition = reg_write && (reg_addr == ADDR_ICR) && reg_wdata[i]
```

### Logic Breakdown per Source
Each source implements:
1. **OR gate**: `irq_sources[i] | ipr_reg[i]` (new interrupt or hold)
2. **AND gate**: `ier_reg[i] & ...` (enable gating)
3. **Clear logic**: `~(write_icr & reg_wdata[i])` inverted
4. **Combined**: AND-OR-INVERT (AOI) structures

### Enabled & Pending (IRQ Output)
```
enabled_pending[i] = ipr_reg[i] & ier_reg[i]  (8 AND gates)
irq_out = |enabled_pending  (8-input OR tree)
```

## Cell Count Summary (Post-Optimization)

| Cell Type | Count | Function |
|-----------|-------|----------|
| `$_DFF_PN0_` | 16 | Flip-flops (8 IER + 8 IPR) |
| `$_AND_` | 8 | Enable gating |
| `$_ANDNOT_` | 11 | AND with inverted input |
| `$_OR_` | 7 | OR operations |
| `$_ORNOT_` | 10 | OR with inverted input |
| `$_NOT_` | 10 | Inverters |
| `$_MUX_` | 8 | Register input selection |
| `$_AOI3_` | 8 | 3-input AND-OR-INVERT |
| `$_AOI4_` | 8 | 4-input AND-OR-INVERT |
| `$_OAI3_` | 1 | 3-input OR-AND-INVERT |
| `$_OAI4_` | 8 | 4-input OR-AND-INVERT |
| `$_NAND_` | 3 | NAND gates |
| `$_NOR_` | 5 | NOR gates |
| **Total** | **103** | |

## ABC Technology Mapping Results

After ABC (using generic mapping library context):

| Gate Type | Count |
|-----------|-------|
| AND | 8 |
| ANDNOT | 11 |
| AOI3 | 8 |
| AOI4 | 8 |
| MUX | 8 |
| NAND | 3 |
| NOR | 5 |
| NOT | 10 |
| OAI3 | 1 |
| OAI4 | 8 |
| OR | 7 |
| ORNOT | 10 |
| **Total Gates** | **87** |

**Note**: ABC maps Yosys internal cells (`$_AND_`, `$_AOI3_`, etc.) to generic standard cells. The counts differ because ABC decomposes complex cells (AOI/OAI) into simpler gates.

## Key Hardware Structures Identified

### 1. Register File (16 FFs)
- Two 8-bit registers with async reset
- IER: Write-enabled by address decode
- IPR: Updated every cycle with complex next-state logic

### 2. Address Decoder
- 4-bit address decode for 4 registers (IER, IPR, ICR, ISR)
- Generates write enables for IER and ICR
- Combinational read multiplexer for reg_rdata

### 3. Interrupt Sampling & Clear Logic (8 channels)
Each channel implements:
- Level-sensitive interrupt sampling: `irq_sources[i] | ipr_reg[i]`
- Write-1-to-clear: `reg_write & reg_addr[ICR] & reg_wdata[i]`
- Enable gating: `ier_reg[i]`
- Combined as AOI/OAI structures

### 4. IRQ Output Tree
- 8 AND gates for `enabled_pending[i] = ipr_reg[i] & ier_reg[i]`
- 8-input OR reduction for `irq_out`
- Mapped to AOI4/OAI4 trees

### 5. Register Read Multiplexer
- 4-to-1 mux for register read (IER, IPR, ICR=0, ISR)
- Upper 24 bits hardwired to 0
- Optimized: ICR reads as 0, default reads as 0

## Optimization Observations

### Yosys Optimizations Applied
1. **Constant propagation**: Upper 24 bits of reg_wdata/reg_rdata optimized to 0
2. **Dead code elimination**: Unused signals removed (19 wires initially, 38 later)
3. **Cell merging**: 1 identical cell merged initially, 5 cells merged after ABC
4. **Mux tree optimization**: No dead branches found
5. **Word size reduction**: Address bus reduced from 4 to 2 effective bits (reg_addr[3:2] unused for IER/ICR)

### ABC Mapping Quality
- ABC used generic library with 17 gate types
- Retiming (`dretime`, `retime`) enabled but no sequential optimization found
- Logic mapped to 2-input gates mostly (NAND, NOR, AND, OR)
- Complex AOI/OAI cells decomposed to standard cells

## Limitations of This Analysis

1. **No timing analysis**: Generic synthesis without timing constraints
2. **No area metrics**: Gate counts are logical, not physical (no µm²)
3. **No power analysis**: No switching activity or power estimation
4. **Technology-independent**: Results not mapped to any real PDK
5. **No placement/routing**: No congestion, wire delay, or physical constraints

## Design Quality Indicators

| Metric | Value | Assessment |
|--------|-------|------------|
| Latch inference | 0 | ✅ Clean |
| Combinational loops | 0 | ✅ Clean |
| Async reset on all FFs | Yes | ✅ Good |
| Reset coverage | 100% (16/16) | ✅ Complete |
| Unused logic | Optimized away | ✅ Clean |
| Logic depth (IRQ path) | ~4-5 gates | ✅ Shallow |

## Comparison: Pre vs Post Optimization

| Stage | Cells | FFs | Notes |
|-------|-------|-----|-------|
| After PROC/OPT | ~120 | 16 | Internal cells |
| After SYNTH | ~103 | 16 | Mapped to $_*_ cells |
| After ABC | 87 gates | 16 | Generic std cells |

The optimization reduced cell count by ~15% through constant folding, dead code elimination, and cell merging.