# Final Experiment Report

## Agentic RTL Design and Logic Synthesis Experiment
### Programmable Interrupt Aggregation Peripheral

---

## 1. Executive Summary

This experiment demonstrates a complete agentic hardware design workflow using the **VLSI Agent Kit** (@kishore-damam/vlsi-agkit) and open-source EDA tools (Verilator, Icarus Verilog, Yosys). Starting from a natural language hardware requirement, we derived the architecture, implemented synthesizable SystemVerilog RTL, verified RTL quality through linting and compilation, and performed logic synthesis with analysis of the resulting netlist.

**Key Result**: The interrupt controller synthesizes to **16 flip-flops + 87 generic gates** with clean RTL (zero latches, zero combinational loops, full reset coverage).

---

## 2. Original Hardware Requirement

> **Programmable Interrupt Aggregation Peripheral**
>
> Modern SoCs and embedded processors interact with multiple hardware peripherals such as timers, communication interfaces, DMA engines, and external devices. These peripherals can independently generate interrupt requests. A processor may need a compact hardware block that collects interrupt requests, allows software to control which requests are enabled, maintains information about pending interrupts, and notifies the processor when an enabled interrupt requires attention.
>
> Design a small synchronous hardware peripheral suitable for integration into a processor-based system. The peripheral should support eight independent interrupt sources. Software should be able to control interrupt enablement, inspect pending interrupt information, and clear selected pending requests. The hardware should continue monitoring interrupt sources while software accesses the peripheral. The design should behave predictably during reset and concurrent hardware/software activity. The peripheral must provide a clean interface to the processor and should be suitable for implementation in a resource-conscious digital design. The final design must be synthesizable and suitable for a basic open-source RTL-to-logic-synthesis flow.

---

## 3. Design Interpretation & Architecture

### 3.1 Derived Requirements
| Requirement | Implementation |
|-------------|----------------|
| 8 interrupt sources | `irq_sources[7:0]` input port |
| Software enable control | IER register (R/W, 8 bits) |
| Pending interrupt tracking | IPR register (Read, 8 bits) |
| Clear selected pending | ICR register (Write-1-to-clear, 8 bits) |
| Processor notification | `irq_out` = OR of (enabled & pending) |
| Concurrent HW/SW access | Combinational reads, sequential writes |
| Predictable reset | Async active-low reset on all state |

### 3.2 Register Map
| Address | Register | Access | Description |
|---------|----------|--------|-------------|
| 0x0 | IER | R/W | Interrupt Enable Register |
| 0x4 | IPR | R | Interrupt Pending Register |
| 0x8 | ICR | W | Interrupt Clear Register (W1C) |
| 0xC | ISR | R | Interrupt Status Register (enabled & pending) |

### 3.3 Architecture
```
irq_sources[7:0] ──► [Level Sample] ──► (pending | source) & ~clear & enable ──► IPR[7:0]
                           ▲                    │                    │
                           │                    ▼                    ▼
                      ICR write           IER[7:0]              AND tree
                           │                    │                    │
                           └────────────────────┴────────────────────┘
                                                           │
                                                   irq_out = |(IPR & IER)
```

---

## 4. RTL Implementation

### 4.1 File: `rtl/interrupt_controller.sv`
- **Language**: SystemVerilog (IEEE 1800-2017)
- **Lines**: ~180 (including assertions)
- **Style**: `clean-rtl` + `systemverilog-coding` compliant
- **Features**:
  - Parameterized (NUM_SOURCES=8, ADDR_WIDTH=4, DATA_WIDTH=32)
  - Async active-low reset
  - `always_ff` / `always_comb` discipline
  - No latches (default assignments)
  - 5 SVA assertions (guarded by `ASSERTIONS_ON`)

### 4.2 Key Design Decisions
| Decision | Rationale |
|----------|-----------|
| Level-sensitive sampling | Matches typical peripheral behavior |
| Write-1-to-clear (ICR) | Standard pattern, avoids RMW races |
| Combinational register read | Zero wait states, simple bus interface |
| Async reset | ASIC-friendly, reliable power-on |
| 32-bit data bus | Processor bus compatibility (upper 24b unused) |

---

## 5. RTL Quality Checks

### 5.1 Verilator Lint (v5.052)
```
Command: verilator --lint-only -Wall rtl/interrupt_controller.sv
Result: ✅ PASS (0 errors, 0 warnings after pragmas)
```

**Pragmas used for intentional constructs:**
- `/* verilator lint_off UNUSEDSIGNAL */` - Upper 24 bits of reg_wdata, reg_read unused (bus compatibility)
- `/* verilator lint_off SYNCASYNCNET */` - rst_n in async reset + SVA `disable iff`

### 5.2 Icarus Verilog Compilation (v11.0)
```
Command: iverilog -g2012 -o sim.out interrupt_controller.sv tb_interrupt_controller.sv
Result: ✅ PASS (1 warning: unique case quality ignored)
```

### 5.3 Functional Simulation
```
Command: vvp sim.out
Result: ✅ ALL 8 TESTS PASSED
```

**Test Coverage:**
1. Reset state verification
2. IER write/read
3. Interrupt assertion sets pending
4. Disabled source does not set pending
5. Write-1-to-clear (with source deasserted)
6. ISR shows enabled & pending
7. Concurrent HW interrupt + SW clear
8. Multiple source accumulation

---

## 6. Logic Synthesis (Yosys 0.9)

### 6.1 Synthesis Flow
```
read_verilog → hierarchy → proc → opt → memory → opt → synth → abc → opt → write_verilog
```

### 6.2 Synthesis Script (`synthesis/yosys/synthesis.ys`)
- Generic technology-independent flow
- No target library (uses `stdcells.genlib` via ABC)
- Full optimization pipeline enabled

### 6.3 Results Summary

| Metric | Value |
|--------|-------|
| **Flip-Flops** | 16 (8 IER + 8 IPR) |
| **Internal Cells** | 103 |
| **ABC Mapped Gates** | 87 |
| **Logic Depth (IRQ)** | ~4-5 gate levels |
| **Latches** | 0 |
| **Comb. Loops** | 0 |
| **Reset Coverage** | 100% |

### 6.4 Cell Breakdown (Post-Opt)

| Cell | Count | Function |
|------|-------|----------|
| `$_DFF_PN0_` | 16 | State registers |
| `$_AOI4_` / `$_AOI3_` | 16 | IRQ/clear logic |
| `$_OAI4_` / `$_OAI3_` | 9 | Clear logic |
| `$_ANDNOT_` / `$_ORNOT_` | 21 | Gated logic |
| `$_MUX_` | 8 | Register input mux |
| `$_AND_` / `$_OR_` / `$_NOT_` | 25 | Basic gates |
| `$_NAND_` / `$_NOR_` | 8 | Inverted gates |

### 6.5 ABC Mapping (Generic stdcells.genlib)

| Gate | Count |
|------|-------|
| AND / ANDNOT | 19 |
| AOI3 / AOI4 | 16 |
| OAI3 / OAI4 | 9 |
| MUX | 8 |
| OR / ORNOT | 17 |
| NAND / NOR | 8 |
| NOT | 10 |
| **Total** | **87** |

---

## 7. Synthesis Analysis

### 7.1 Inferred Hardware Structures
1. **16-bit register file** (two 8-bit registers with async reset)
2. **4-register address decoder** (IER, IPR, ICR, ISR)
3. **8-channel interrupt sampling** with enable gating and W1C
4. **8-input OR reduction tree** for IRQ output
5. **Register read multiplexer** (4:1 with upper bits zeroed)

### 7.2 Optimization Effectiveness
- **Constant propagation**: Upper 24 bits of data bus eliminated
- **Address decode reduction**: Only 2 address bits effectively used
- **Cell merging**: 6 cells merged across optimization passes
- **Dead code elimination**: 150+ unused wires removed

### 7.3 Quality Indicators
| Indicator | Status |
|-----------|--------|
| No latches | ✅ |
| No comb. loops | ✅ |
| Full reset | ✅ |
| No width mismatches | ✅ |
| Shallow logic | ✅ (IRQ: 4-5 levels) |

---

## 8. Key Observations

### 8.1 Design Quality
- **Compact**: Only 16 FFs for 8-source controller
- **Correct by construction**: Zero lint errors, full reset coverage
- **Technology-portable**: Generic synthesis, no vendor primitives

### 8.2 Tool Flow Insights
| Tool | Role | Experience |
|------|------|------------|
| VLSI Agent Kit | Workflow guidance | Provided structured design/lint/synth workflows |
| Verilator | Linting | Fast, thorough, pragmatic warnings |
| Icarus Verilog | Compilation/Sim | Good SV support, minor unique case limitation |
| Yosys | Synthesis | Powerful optimization, generic flow works well |

### 8.3 Agentic Workflow Benefits
1. **Structured derivation**: Requirement → Architecture → RTL → Verify → Synthesize
2. **Skill-based guidance**: `clean-rtl`, `systemverilog-coding`, `synthesis-guidelines`
3. **Workflow enforcement**: Design → Lint → Synthesize sequence
4. **Reproducibility**: Scripts and logs capture exact steps

---

## 9. Limitations

| Limitation | Impact | Mitigation |
|------------|--------|------------|
| No timing constraints | Cannot verify max frequency | Add SDC for target |
| Generic cells only | No physical area/timing | Map to target PDK |
| No power analysis | Cannot estimate power | Use activity-aware tools |
| No formal verification | Only simulation coverage | Add formal properties |
| Yosys 0.9 SV support | Limited SV features | Use Verilog-2001 for synth |
| No clock gating | Missed low-power opportunity | Add enable-based gating |

---

## 10. Conclusions

### 10.1 Experiment Success Criteria
| Criterion | Met? | Evidence |
|-----------|------|----------|
| RTL from requirement | ✅ | Derived architecture, registers, interface |
| Synthesizable RTL | ✅ | Yosys synthesis successful |
| Lint clean | ✅ | Verilator 0 errors |
| Compilation clean | ✅ | Icarus Verilog 0 errors |
| Simulation passes | ✅ | 8/8 tests pass |
| Synthesis completes | ✅ | Yosys 0 errors, 103 cells |
| Netlist analyzable | ✅ | 16 FFs, 87 gates documented |

### 10.2 Demonstrated Capabilities
1. **Agentic requirement analysis** - Natural language → structured spec
2. **Best-practice RTL coding** - Clean-rtl, SV coding standards
3. **Automated quality gates** - Lint → Compile → Simulate → Synthesize
4. **Open-source EDA closure** - Verilator + Icarus + Yosys
5. **Synthesis result interpretation** - Gate-level analysis from generic flow

### 10.3 Reproducibility
All steps are scripted and logged:
- `scripts/run_lint.sh` - Verilator lint
- `scripts/run_iverilog.sh` - Compile + simulate
- `scripts/run_synthesis.sh` - Yosys synthesis
- `synthesis/yosys/synthesis.ys` - Synthesis script
- Logs preserved in `lint/`, `synthesis/yosys/`

---

## 11. Files for Review

| Category | Key Files |
|----------|-----------|
| **Requirement** | `problem_statement/original_requirement.md`, `problem_statement/requirement_analysis.md` |
| **RTL** | `rtl/interrupt_controller.sv`, `rtl/tb_interrupt_controller.sv` |
| **Lint** | `lint/verilator/lint.log`, `lint/iverilog/compile_final.log`, `lint/iverilog/sim_final.log` |
| **Synthesis** | `synthesis/yosys/synthesis.ys`, `synthesis/yosys/synthesis_final.log`, `synthesis/yosys/synthesized_netlist.v` |
| **Analysis** | `synthesis/analysis/inferred_hardware.md`, `synthesis/analysis/optimization_analysis.md`, `synthesis/analysis/synthesis_results.md` |
| **Scripts** | `scripts/run_lint.sh`, `scripts/run_iverilog.sh`, `scripts/run_synthesis.sh` |

---

## 12. Acknowledgment

This experiment was conducted using the **VLSI Agent Kit** by Kishore Damam (@kishore-damam/vlsi-agkit), which provided the workflow structure, skills (`clean-rtl`, `systemverilog-coding`, `synthesis-guidelines`, etc.), and agent definitions (`rtl-designer`, `lint-reviewer`, `synthesis-engineer`) that guided the design, verification, and synthesis process.

The open-source EDA tools used:
- **Verilator** (v5.052) - RTL linting
- **Icarus Verilog** (v11.0) - Compilation & simulation
- **Yosys** (0.9) - Logic synthesis

---

*Experiment completed: 2026-12-22*
*Environment: Linux (WSL2), open-source tools only*