# ⚙️ Agentic RTL Design & Logic Synthesis

**Experiment:** Programmable Interrupt Aggregation Peripheral  
**Scope:** One RTL design followed by lint, compile/simulation, Yosys synthesis and analysis. This folder contains the first synthesis-agent experiment only; a separate RTL implementation comparison is not included here.

## 🎯 Objective

Demonstrate an agent-assisted RTL-to-synthesis workflow that begins with a natural-language hardware requirement and produces a documented, synthesizable design plus actual open-source EDA results.

## 🧩 Design at a Glance

The peripheral aggregates eight level-sensitive interrupt requests. Software can enable individual sources, inspect pending state, clear selected pending bits, and read the combined enabled/pending status.

| Register | Offset | Access | Purpose |
|---|---:|---|---|
| IER | 0x0 | Read/Write | Enable mask for 8 sources |
| IPR | 0x4 | Read | Pending bits |
| ICR | 0x8 | Write | Write-1-to-clear mask |
| ISR | 0xC | Read | Enabled and pending status |

The design uses a simple 32-bit register interface, 8-bit internal masks, asynchronous active-low reset, and a combined processor interrupt output. See the [architecture](documentation/architecture.md) and [design decisions](documentation/design_decisions.md).

## 🔄 Workflow

```mermaid
flowchart LR
    A[Indirect hardware requirement] --> B[Kit-guided requirement analysis]
    B --> C[Architecture and RTL]
    C --> D[Verilator lint]
    D --> E[Icarus compile and simulation]
    E --> F[Yosys synthesis and optimization]
    F --> G[Netlist, schematic and statistics]
    G --> H[Hardware inference and final report]
```

## 🧰 Tools

| Tool | Role | Reported version |
|---|---|---|
| Claude Code + VLSI-agkit | Agent-assisted design/workflow | Kit repository credited below |
| Verilator | RTL lint | 5.052 |
| Icarus Verilog / VVP | Compile and simulation | 11.0 |
| Yosys | Generic RTL synthesis | 0.9 |
| ABC | Logic optimization/mapping within Yosys | Bundled with Yosys |

## 🧪 Recorded Results

- Verilator: lint log reports 0 errors and 0 warnings for the recorded invocation.
- Icarus Verilog: compile completed; one message notes that unique/unique0 qualities are ignored.
- Simulation: the committed simulation log reports **8/8 test cases passed**.
- Yosys: synthesis completed in the recorded run.
- Reported sequential logic: **16 flip-flops** (8-bit IER + 8-bit IPR).
- Reported Yosys generic internal cell count: **103**.
- Reported ABC mapping result: **87 mapped cells** in the flow's generic mapping context.

⚠️ These counts are tool- and flow-specific generic logic statistics. They are not a standard-cell library area, silicon area, power, or timing result. See the synthesis log and [results report](synthesis/analysis/synthesis_results.md).

## 🗂️ Folder Guide

- [problem_statement/](problem_statement/README.md) — initial requirement, design prompt and derived analysis
- [rtl/](rtl/README.md) — SystemVerilog design and self-checking testbench
- [lint/](lint/README.md) — Verilator and Icarus logs
- [synthesis/yosys/](synthesis/yosys/README.md) — synthesis input, script, log, netlist and DOT schematic
- [synthesis/analysis/](synthesis/analysis/README.md) — inferred hardware, optimization and result interpretation
- [documentation/](documentation/README.md) — architecture, design decisions, RTL walkthrough and synthesis flow
- [reports/](reports/README.md) — final report, results summary and tool execution evidence
- [screenshots/](screenshots/README.md) — visual checkpoints from the experiment

## 📖 Key Files

- [Original requirement](problem_statement/original_requirement.md)
- [Prompt used for RTL design](problem_statement/design_prompt.md)
- [Generated RTL](rtl/interrupt_controller.sv)
- [Testbench](rtl/tb_interrupt_controller.sv)
- [Yosys script](synthesis/yosys/synthesis.ys)
- [Yosys synthesis log](synthesis/yosys/synthesis.log)
- [Final experiment report](reports/final_experiment_report.md)

## 🧠 VLSI Agent Kit and Skill Usage

The experiment was conducted with Claude Code and the [VLSI Agent Kit](https://github.com/KishoreDamam/VLSI-agkit). The committed experiment report names these kit workflows/skills:

| Kit workflow / skill (as recorded in experiment docs) | Role in the experiment |
|---|---|
| `/design` | Requirement interpretation, architecture and RTL generation |
| `clean-rtl` | RTL cleanliness, latch avoidance and coding quality |
| `systemverilog-coding` | SystemVerilog style and synthesizable coding practices |
| `/synthesize` | Synthesis workflow orchestration |
| `synthesis-guidelines` | Reset style, latch prevention, combinational-loop avoidance and synthesis-friendly RTL |
| `timing-constraints` | Listed as a required synthesis workflow resource; no SDC-constrained timing analysis is claimed in this generic synthesis experiment |

The [final experiment report](reports/final_experiment_report.md), [tool execution summary](reports/tool_execution_summary.md), and skill-reading screenshots in [screenshots/](screenshots/README.md) are the repository's available workflow evidence. This project documents skill/workflow names and reported use; it does not include copied SKILL.md files or a line-by-line audit of every skill instruction.

This repository is an independent experiment using the kit—not the kit itself. Skill names and descriptions are not a substitute for original SKILL.md content; detailed compliance claims should be tied to recorded file-reading and execution evidence.

## ♻️ Reproduce

Review the [tool execution summary](reports/tool_execution_summary.md) for recorded commands and environment. The synthesis script reads the Yosys-compatible RTL in its own folder, so run Yosys from synthesis/yosys/ as documented in [synthesis flow](documentation/synthesis_flow.md). Re-run tools locally to independently confirm committed results.

## ⚠️ Limitations

- This is a compact educational peripheral, not a complete production interrupt controller or bus protocol IP.
- Interrupt inputs are sampled as level-sensitive signals; asynchronous inputs require system-level clock-domain synchronization before use.
- Generic synthesis statistics do not represent physical implementation metrics.
- Tool outputs and generated RTL require human engineering review.


## 📖 Related Newsletter

[Read the LinkedIn newsletter: Meet Synthesis AI Agent](https://www.linkedin.com/pulse/meet-synthesis-ai-agent-engineer-dutt-panchal-jkuuf)

## 🙏 Credits

This experiment uses [VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit), created by [Kishore Damam](https://github.com/KishoreDamam). Credit and thanks to Kishore Damam for sharing the VLSI-focused agent skills/workflows. All experiment-specific RTL, prompts, reports and artifacts are documented in this repository.
