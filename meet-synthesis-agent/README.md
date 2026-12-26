# Agentic RTL Design & Logic Synthesis Experiment

**Programmable Interrupt Aggregation Peripheral** — End-to-end demonstration of AI-agent-driven RTL design through logic synthesis using open-source EDA tools.

---

## Overview

This repository contains the complete artifact set from an experiment demonstrating an **agentic RTL-to-synthesis workflow** using the [VLSI Agent Kit](https://github.com/KishoreDamam/VLSI-agkit) (`@kishore-damam/vlsi-agkit`) and open-source EDA tools:

| Phase | Tool | Purpose |
|-------|------|---------|
| **Design** | VLSI Agent Kit (`/design` workflow) | Requirement → Architecture → RTL |
| **Lint** | Verilator 5.052 | Pre-synthesis RTL quality checking |
| **Compile** | Icarus Verilog 11.0 | RTL compilation + functional simulation |
| **Synthesize** | Yosys 0.9 + ABC | Technology-independent logic synthesis |
| **Analyze** | Manual + Tool Reports | Netlist structure, optimization analysis |

**No commercial tools were used.** All steps executed with free, open-source software.

---

## Hardware Specification

**Programmable Interrupt Aggregation Peripheral** with:
- 8 interrupt sources (level-sensitive sampling)
- Software-controllable enable per source (Interrupt Enable Register — IER)
- Pending interrupt tracking (Interrupt Pending Register — IPR)
- Write-1-to-clear mechanism (Interrupt Clear Register — ICR)
- Status reporting of enabled & pending (Interrupt Status Register — ISR)
- Single-cycle register bus interface (zero wait states)
- Asynchronous active-low reset

---

## Repository Structure

```
meet-synthesis-agent/
├── problem_statement/
│   ├── original_requirement.md      # Natural language requirement
│   ├── requirement_analysis.md      # Derived functional spec, interface, architecture
│   └── design_prompt.md             # Prompt used for RTL generation
├── rtl/
│   ├── interrupt_controller.sv      # SystemVerilog RTL (180 lines, 5 SVA assertions)
│   ├── tb_interrupt_controller.sv   # Self-checking testbench (8 test cases)
│   ├── sim.out                      # Simulation log (ALL 8 TESTS PASSED)
│   └── debug_tb.sv                  # Debug testbench
├── lint/
│   ├── verilator/lint.log           # Verilator: 0 errors, 0 warnings (after pragmas)
│   └── iverilog/                    # Icarus compile + sim logs
├── synthesis/
│   └── yosys/
│       ├── interrupt_controller_synth.v  # Verilog-2001 version for Yosys
│       ├── synthesis.ys                   # Yosys synthesis script
│       ├── synthesized_netlist.v          # Gate-level netlist (16 FFs + 87 gates)
│       ├── synthesis.log                  # Full synthesis log
│       └── interrupt_controller.dot       # Schematic (Graphviz DOT)
├── synthesis/analysis/
│   ├── inferred_hardware.md         # Gate-level structure analysis
│   ├── optimization_analysis.md     # Yosys pass-by-pass optimization analysis
│   └── synthesis_results.md         # Quantitative synthesis metrics
├── documentation/
│   ├── architecture.md              # Block diagram, interfaces, timing diagrams
│   ├── design_decisions.md          # 14 design decisions with rationale
│   ├── rtl_explanation.md           # Line-by-line RTL walkthrough
│   └── synthesis_flow.md            # Yosys flow documentation
├── reports/
│   ├── final_experiment_report.md   # Complete technical report
│   ├── tool_execution_summary.md    # All commands and outputs
│   └── results_summary.md           # Quantitative results table
├── scripts/                         # (Reserved for automation scripts)
├── screenshots/                     # (Reserved for visual evidence)
├── actual_tool_outputs/             # (Reserved for raw tool outputs)
├── results/                         # (Reserved for results)
└── README.md                        # This file
```

---

## Quick Start

### Prerequisites
```bash
# Ubuntu/Debian
sudo apt-get install verilator iverilog yosys

# Or via conda
conda install -c conda-forge verilator iverilog yosys
```

### Run Lint (Verilator)
```bash
cd rtl
verilator --lint-only -Wall --top-module interrupt_controller interrupt_controller.sv
```

### Run Simulation (Icarus Verilog)
```bash
cd rtl
iverilog -g2012 -o sim.out interrupt_controller.sv tb_interrupt_controller.sv
vvp sim.out
# Expected: "=== ALL TESTS PASSED ==="
```

### Run Synthesis (Yosys)
```bash
cd synthesis/yosys
yosys -s synthesis.ys
# Check synthesized_netlist.v for gate-level netlist
```

---

## Key Results Summary

| Category | Metric | Result |
|----------|--------|--------|
| **RTL** | Lines of SystemVerilog | ~180 |
| | Parameters | 3 (NUM_SOURCES, ADDR_WIDTH, DATA_WIDTH) |
| | Registers | 2 (IER: 8b, IPR: 8b) |
| | SVA Assertions | 5 (guarded by `ASSERTIONS_ON`) |
| **Lint** | Verilator Errors | 0 |
| | Verilator Warnings | 0 (after pragmas) |
| | Icarus Errors | 0 |
| | Icarus Warnings | 1 (cosmetic: unique case) |
| **Simulation** | Tests Passed | **8/8** |
| | Coverage | Reset, R/W, Enable, Pending, Clear, ISR, Concurrency, Multi-source |
| **Synthesis** | Flip-Flops | 16 (2 × 8-bit async reset) |
| | Internal Cells (Yosys) | 103 |
| | ABC Mapped Gates | 87 (generic stdcells) |
| | Logic Depth (IRQ) | ~4-5 gate levels |
| | Latches Inferred | 0 |
| | Combinational Loops | 0 |
| | Reset Coverage | 100% (16/16 FFs) |

---

## Netlist Structure

```
interrupt_controller
├── ier_reg[7:0]     → 8× $_DFF_PN0_ (async active-low reset)
├── ipr_reg[7:0]     → 8× $_DFF_PN0_ (async active-low reset)
├── Address Decode   → Combinational (4 registers: 0x0, 0x4, 0x8, 0xC)
├── IRQ Output Tree  → 8× AND + OR reduction (AOI4/OAI4 cells)
├── Per-Source Logic → 8× (OR + AND + AOI/OAI for clear logic)
└── Read Mux         → 4:1 with zero-padding to 32 bits
```

### Cell Breakdown (Post-ABC, 87 generic gates)
| Gate Type | Count | Function |
|-----------|-------|----------|
| AND / ANDNOT | 19 | Enable gating, clear logic |
| AOI3 / AOI4 | 16 | IRQ/pending logic |
| OAI3 / OAI4 | 9 | Clear logic |
| MUX | 8 | Register input selection |
| OR / ORNOT | 17 | IRQ tree, address decode |
| NAND / NOR | 8 | Inverted logic |
| NOT | 10 | Inverters |

---

## VLSI Agent Kit Workflows Used

This experiment followed the VLSI Agent Kit's standard workflows:

| Workflow | Agent | Skills Referenced |
|----------|-------|-------------------|
| `/design` | rtl-designer | clean-rtl, systemverilog-coding |
| `/lint` | lint-reviewer | (Verilator built-in rules) |
| `/verify` | verification-engineer | (custom testbench) |
| `/synthesize` | synthesis-engineer | synthesis-guidelines, timing-constraints |

The `synthesis-guidelines` skill informed:
- Async active-low reset coding style
- Latch prevention via default assignments
- Combinational loop avoidance
- Synthesis-friendly RTL patterns

---

## Documentation Index

| Document | Description |
|----------|-------------|
| `documentation/architecture.md` | Block diagram, register map, signal interfaces, timing diagrams |
| `documentation/design_decisions.md` | 14 decisions (reset style, clear semantics, bus protocol, etc.) |
| `documentation/rtl_explanation.md` | Line-by-line RTL walkthrough with rationale |
| `documentation/synthesis_flow.md` | Yosys flow stages, ABC mapping, target adaptation guide |
| `synthesis/analysis/inferred_hardware.md` | Gate-level structure deep-dive |
| `synthesis/analysis/optimization_analysis.md` | Pass-by-pass Yosys optimization log analysis |
| `synthesis/analysis/synthesis_results.md` | Metrics summary with cell counts |
| `reports/final_experiment_report.md` | Complete technical narrative |
| `reports/tool_execution_summary.md` | Every command run with captured output |
| `reports/results_summary.md` | Quantitative results table |

---

## Reproducibility

All commands, tool versions, and outputs are documented in:
- `reports/tool_execution_summary.md` — Full command log
- `reports/results_summary.md` — Quantitative summary
- `synthesis/yosys/synthesis.log` — Raw Yosys output
- `lint/verilator/lint.log` — Raw Verilator output
- `lint/iverilog/sim_final.log` — Raw simulation output

To reproduce:
```bash
# 1. Lint
verilator --lint-only -Wall --top-module interrupt_controller rtl/interrupt_controller.sv

# 2. Compile & Simulate
iverilog -g2012 -o rtl/sim.out rtl/interrupt_controller.sv rtl/tb_interrupt_controller.sv
vvp rtl/sim.out

# 3. Synthesize
cd synthesis/yosys && yosys -s synthesis.ys
```

**Tool Versions:**
- Verilator: 5.052
- Icarus Verilog: 11.0
- Yosys: 0.9 (git sha1 1979e0b)
- VLSI Agent Kit: Local (GitHub: KishoreDamam/VLSI-agkit)

---

## Future Extensions

| Enhancement | Description |
|-------------|-------------|
| **PDK Mapping** | Target sky130, GF180, or other open PDKs with `-liberty` |
| **Timing Constraints** | Add SDC for STA-driven synthesis |
| **Clock Gating** | Activity-based gating on IPR register |
| **Formal Verification** | Equivalence check RTL ↔ Netlist (Yosys `equiv`) |
| **Power Analysis** | Switching activity annotation + power estimation |
| **Priority Encoder** | Add interrupt prioritization logic |
| **Physical Implementation** | Place & route with OpenROAD |

---

## License

This experiment repository is released under the MIT License. The VLSI Agent Kit is distributed via npm as `@kishore-damam/vlsi-agkit`.

---

## Acknowledgments

- **VLSI Agent Kit** by Kishore Damam — Agent/skill/workflow framework for VLSI
- **Yosys** — Open synthesis suite (Clifford Wolf et al.)
- **ABC** — Berkeley logic synthesis/verification (Alan Mishchenko et al.)
- **Verilator** — Fast SystemVerilog linter/simulator (Wilson Snyder et al.)
- **Icarus Verilog** — Verilog compiler/simulator (Stephen Williams et al.)

---

*Generated as part of an agentic RTL design experiment demonstrating open-source EDA flow completeness.*