# 🤖 Agentic AI for VLSI Design Projects

A practical, evidence-focused portfolio exploring how specialized AI agents can assist semiconductor design and verification workflows. This repository documents agent-led engineering tasks, the generated artifacts, tool interactions, reviews, and known limitations—not a claim that AI replaces experienced engineers.

Built with [Claude Code](https://docs.anthropic.com/en/docs/claude-code) and the [VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit) skill/workflow kit by [Kishore Damam](https://github.com/KishoreDamam).

## 🧭 Project Map

| Project | Design / input | What the agent demonstrates | Status |
|---|---|---|---|
| [🤖 RTL Designer Agent](meet-rtl-designer-agent/README.md) | 32-bit AXI4-Lite slave peripheral | Specification interpretation, architecture/FSM planning, RTL generation, review and documentation | RTL and supporting project artifacts complete; see project report for verification evidence |
| [🧪 DV Agent — SystemVerilog HDL](meet-design-verification-agent/Agentic%20Design%20Verification%20using%20SystemVerilog%20HDL/README.md) | 4-bit combinational ALU | Testbench creation, simulator invocation, self-checking tests, logs and VCD generation using Icarus Verilog | Open-source simulation workflow and artifacts are documented; check committed report/log for exact run evidence |
| [🧪 DV Agent — SystemVerilog + UVM](meet-design-verification-agent/Agentic%20Design%20Verification%20using%20SystemVerilog%20and%20UVM/README.md) | 2-client round-robin arbiter with backpressure | Verification plan, UVM architecture/source, directed/random test intent, scoreboard, assertions, coverage model and verification reasoning | UVM source/artifacts completed; **Vivado/xsim and Verilator simulation integration remains unresolved** |
| [🔎 DV Agent — Waveform Debugging](meet-design-verification-agent/Agentic%20AI%20Waveform%20Debugging/Prompt/Prompt.txt) | Supplied 8-bit ALU VCD | Agent reads waveform, analyzes signal activity/timing, produces a structured report; GTKWave supports visual review | Analysis artifacts and screenshots included; this is a waveform-analysis exercise, not arbiter simulation evidence |

## 📚 How to Explore

1. Start with the relevant project's README.
2. Read the specification or input artifact before looking at generated outputs.
3. Inspect prompts, agent workflow/reasoning, source code, reports, and screenshots.
4. Distinguish **generated**, **reviewed**, **compiled**, **simulated**, and **passed**. These are separate milestones.
5. For runnable projects, use the documented tools and commands and confirm the result from real logs.

## 🧩 RTL Designer Agent

The RTL project targets a 32-bit AXI4-Lite slave peripheral with a control register and a read-only status register. Its artifacts cover the problem statement, architecture and read/write FSM notes, SystemVerilog RTL, design prompt, execution summary, and RTL review report.

- [Project guide](meet-rtl-designer-agent/README.md)
- [AXI4-Lite specification](meet-rtl-designer-agent/problem-statement/axi4_lite_specification.md)
- [RTL source](meet-rtl-designer-agent/rtl/axi4_lite_slave.sv)
- [Architecture notes](meet-rtl-designer-agent/architecture/architecture_notes.md)
- [RTL review report](meet-rtl-designer-agent/review/rtl_review_report.md)
- [Agent execution summary](meet-rtl-designer-agent/results/execution_summary.md)

## 🧪 Design Verification Agent: Three Independent Exercises

The DV work is split into separate projects to show different verification tasks and avoid presenting them as one monolithic flow.

### 1. SystemVerilog HDL design + testbench

A compact 4-bit ALU exercise with RTL and a self-checking testbench. The project includes simulation scripts/Makefile, logs, a VCD waveform, and screenshots. It is the lightweight example for demonstrating direct agent-to-EDA interaction using Icarus Verilog and GTKWave.

[Open the project README](meet-design-verification-agent/Agentic%20Design%20Verification%20using%20SystemVerilog%20HDL/README.md)

### 2. SystemVerilog + UVM

A 2-client round-robin arbiter supporting request arbitration and downstream backpressure. The work includes design/specification material, verification planning, UVM components, directed and random test classes, scoreboard/reference-model logic, SVA/assertion and coverage planning, scripts, agent outputs, screenshots, and workflow documentation.

The testbench artifacts are available for review, but simulator integration has not yet completed successfully with Vivado/xsim or Verilator. **No passing regression, measured coverage closure, successful assertion run, or completed formal proof is claimed.** This limitation is current project status and will be revisited in future simulator-integration work.

[Open the UVM project README](meet-design-verification-agent/Agentic%20Design%20Verification%20using%20SystemVerilog%20and%20UVM/README.md)

### 3. Waveform debugging

A separate agent task analyzes a provided 8-bit ALU VCD file. It reads waveform data and generates a detailed signal/timing/behavior summary, while GTKWave screenshots provide visual context for human review. The input waveform is **not** an arbiter UVM simulation result.

[Waveform input](meet-design-verification-agent/Agentic%20AI%20Waveform%20Debugging/Input/test_alu_8bit.vcd) · [Analysis report](meet-design-verification-agent/Agentic%20AI%20Waveform%20Debugging/Output/vcd_analysis_summary.txt) · [Prompt](meet-design-verification-agent/Agentic%20AI%20Waveform%20Debugging/Prompt/Prompt.txt)

## 🧰 Technologies

- Claude Code — agent runtime, file/tool interaction and iterative engineering
- VLSI-agkit — role-specific skills/workflows
- Verilog and SystemVerilog — RTL and testbench source
- Icarus Verilog / VVP — open-source HDL compile and simulation in the ALU exercise
- GTKWave — VCD waveform viewing
- UVM 1.2 — structured verification environment in the arbiter exercise
- Vivado 2024.2 / xsim and Verilator — explored for UVM simulation; integration remains an open issue

## 🧠 Engineering Principles

- Specification-driven work and traceable requirements
- Independent verification rather than assuming generated RTL is correct
- Human review of AI-generated designs, tests, and reports
- Evidence-based status: no invented PASS, coverage, proof, or bug claims
- Reproducible prompts, sources, scripts, and logs
- Clear disclosure of tool limitations and incomplete flows

## 🙏 Acknowledgement

This portfolio uses [VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit), created by [Kishore Damam](https://github.com/KishoreDamam). Thanks to Kishore for sharing the kit and its VLSI-focused agent workflows. The kit remains its author's work; this repository documents independent experiments using it.

## 🔭 Future Work

Further projects will explore simulator integration, more practical agent-to-EDA workflows, and additional VLSI agent roles. The current UVM simulation issue is explicitly left as an open engineering task rather than represented as solved.

⭐ Feedback and suggestions are welcome.

## 🧠 How the Agents Work

**RTL Designer Agent** focuses on producing a hardware implementation from requirements. It interprets the specification, plans the datapath/control and FSMs, generates RTL, then reviews the source and records tool-check evidence. The engineer remains responsible for reviewing protocol correctness and deciding whether the design is ready.

**Design Verification Agent** focuses on checking behavior rather than implementing the DUT. Depending on the task, it creates a self-checking HDL testbench, builds a UVM verification environment, or analyzes an existing waveform. It uses specifications and expected behavior to create checks, invokes available tools when possible, and reports evidence and limitations.

### Typical agent-assisted engineering loop

```mermaid
flowchart TD
    A[Engineer defines task and constraints] --> B[Agent reads specification and project files]
    B --> C[Plan architecture or verification strategy]
    C --> D[Generate / update source and documentation]
    D --> E[Review and run available EDA checks]
    E --> F{Tool feedback or issues?}
    F -->|Yes| G[Analyze logs and refine]
    G --> D
    F -->|No / checks complete| H[Summarize artifacts, evidence and limitations]
    H --> I[Human engineering review]
```

### Waveform debugging snapshot

The separate waveform-debugging exercise uses an existing ALU VCD as input; it is not the UVM arbiter waveform.

![GTKWave view of the supplied ALU waveform](meet-design-verification-agent/Agentic%20AI%20Waveform%20Debugging/Screenshots/open_gtkwave.png)

[Open the waveform-debugging project and report](meet-design-verification-agent/Agentic%20AI%20Waveform%20Debugging/README.md)
