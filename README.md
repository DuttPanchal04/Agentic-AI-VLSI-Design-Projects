# 🤖 Agentic AI for VLSI Chip Design Projects

A practical, evidence-focused portfolio exploring how specialized AI agents can assist semiconductor design and verification workflows. This repository documents agent-led engineering tasks, generated artifacts, tool interactions, reviews, and known limitations—not a claim that AI replaces experienced engineers.

Built with [Claude Code](https://docs.anthropic.com/en/docs/claude-code) and [VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit), the VLSI-focused skill/workflow kit created by [Kishore Damam](https://github.com/KishoreDamam).

## 🧭 Project Map

| Project | Design / input | What it demonstrates | Status |
|---|---|---|---|
| [🤖 RTL Designer Agent](meet-rtl-designer-agent) | 32-bit AXI4-Lite slave peripheral | Requirement interpretation, architecture/FSM planning, RTL generation and review | RTL and supporting artifacts complete; consult its report for verification evidence |
| [🧪 DV Agent — SystemVerilog HDL](meet-design-verification-agent/Agentic%20Design%20Verification%20using%20SystemVerilog%20HDL) | 4-bit combinational ALU | Testbench creation, simulator invocation, self-checking tests, logs and VCD using Icarus Verilog | Open-source simulation artifacts documented |
| [🧪 DV Agent — SystemVerilog + UVM](meet-design-verification-agent/Agentic%20Design%20Verification%20using%20SystemVerilog%20and%20UVM) | 2-client round-robin arbiter with backpressure | Verification plan, UVM architecture/source, scoreboard, assertions and coverage planning | UVM source/artifacts completed; simulator integration remains unresolved |
| [🔎 DV Agent — Waveform Debugging](meet-design-verification-agent/Agentic%20AI%20Waveform%20Debugging) | Supplied 8-bit ALU VCD | Waveform reading, signal activity/timing analysis and structured reporting | Analysis and screenshots included; not arbiter simulation evidence |
| [⚙️ Synthesis Agent — RTL to Yosys](meet-synthesis-agent) | Programmable 8-source interrupt aggregation peripheral | Requirement-to-RTL workflow, linting, compilation, simulation, Yosys synthesis, generic-cell analysis and skill/workflow documentation | First synthesis experiment completed; see logs and report for exact results |\n| [⏱️ Timing Analyst Agent](meet-timing-analyst-agent) | 16-bit registered ALU; relaxed 10 ns then tight 4 ns clock target | Reads real OpenSTA timing reports, identifies critical paths, explores RTL optimization candidates, and re-runs lint, simulation, synthesis and STA under fixed constraints | Eight autonomous candidates evaluated; best slack −0.22 ns, but timing closure not achieved |

## 📚 How to Explore

1. Start with the relevant project's README.
2. Read the original specification or input artifact before reviewing generated outputs.
3. Inspect prompts, architecture notes, RTL/testbench, scripts, reports and screenshots.
4. Distinguish **generated**, **reviewed**, **compiled**, **simulated**, **synthesized**, and **passed**. These are separate milestones.
5. For runnable projects, follow documented commands and confirm results from committed logs.
6. Treat AI-generated design and analysis as engineering work requiring human review.

## 🧩 RTL Designer Agent

The RTL project targets a 32-bit AXI4-Lite slave peripheral with a control register and a read-only status register. Artifacts cover the problem statement, architecture and read/write FSM notes, SystemVerilog RTL, design prompt, execution summary and RTL review report.

- [Project guide](meet-rtl-designer-agent/README.md)
- [AXI4-Lite specification](meet-rtl-designer-agent/problem-statement/axi4_lite_specification.md)
- [RTL source](meet-rtl-designer-agent/rtl/axi4_lite_slave.sv)
- [Architecture notes](meet-rtl-designer-agent/architecture/architecture_notes.md)
- [RTL review report](meet-rtl-designer-agent/review/rtl_review_report.md)
- [Agent execution summary](meet-rtl-designer-agent/results/execution_summary.md)

## 🧪 Design Verification Agent: Three Exercises

### 1. SystemVerilog HDL design + testbench

A compact 4-bit ALU exercise with RTL and a self-checking testbench. Includes simulation scripts/Makefile, logs, VCD waveform and screenshots. Demonstrates direct agent-to-EDA interaction using Icarus Verilog and GTKWave.

[Open the project README](meet-design-verification-agent/Agentic%20Design%20Verification%20using%20SystemVerilog%20HDL/README.md)

### 2. SystemVerilog + UVM

A 2-client round-robin arbiter supporting request arbitration and downstream backpressure. Includes design/specification material, verification planning, UVM components, directed/random test classes, scoreboard/reference-model logic, assertion and coverage planning, scripts, agent outputs, screenshots and workflow documentation.

Simulator integration has not yet completed successfully with Vivado/xsim or Verilator. **No passing regression, measured coverage closure, successful assertion run, or completed formal proof is claimed.**

[Open the UVM project README](meet-design-verification-agent/Agentic%20Design%20Verification%20using%20SystemVerilog%20and%20UVM/README.md)

### 3. Waveform debugging

A separate agent task analyzes a provided 8-bit ALU VCD file and generates a signal/timing/behavior summary. GTKWave screenshots provide visual context for human review. The input waveform is **not** an arbiter UVM simulation result.

[Waveform input](meet-design-verification-agent/Agentic%20AI%20Waveform%20Debugging/Input/test_alu_8bit.vcd) · [Analysis report](meet-design-verification-agent/Agentic%20AI%20Waveform%20Debugging/Output/vcd_analysis_summary.txt) · [Prompt](meet-design-verification-agent/Agentic%20AI%20Waveform%20Debugging/Prompt/Prompt.txt)

## ⚙️ Synthesis Agent: RTL-to-Logic Synthesis

This experiment starts from an indirect real-world requirement for an **8-source programmable interrupt aggregation peripheral**. The agent derives the design interpretation and register-mapped architecture, generates synthesizable RTL, and documents the flow through open-source EDA checks and Yosys synthesis.

The flow includes requirement and architecture analysis, SystemVerilog RTL generation using VLSI-agkit workflows, Verilator lint, Icarus Verilog compilation and functional simulation, Yosys generic logic synthesis and optimization, netlist and schematic generation, inferred-hardware analysis, and experiment reporting.

**Recorded evidence:** the committed simulation log shows 8/8 test cases passing. The Verilator log records a clean lint run. Icarus reports that it ignores the unique/unique0 case quality (a tool limitation). Yosys results report 16 inferred flip-flops, 103 generic internal cells, and an ABC mapping summary of 87 cells.

These are **generic synthesis results**, not standard-cell area, physical area, timing closure, or power estimates. Review actual logs and reports before drawing conclusions.

- [Synthesis project guide](meet-synthesis-agent/README.md)
- [Original hardware requirement](meet-synthesis-agent/problem_statement/original_requirement.md)
- [Requirement analysis](meet-synthesis-agent/problem_statement/requirement_analysis.md)
- [Generated RTL](meet-synthesis-agent/rtl/interrupt_controller.sv)
- [Architecture documentation](meet-synthesis-agent/documentation/architecture.md)
- [Yosys synthesis script](meet-synthesis-agent/synthesis/yosys/synthesis.ys)
- [Yosys log](meet-synthesis-agent/synthesis/yosys/synthesis.log)
- [Synthesis results](meet-synthesis-agent/synthesis/analysis/synthesis_results.md)
- [Final experiment report](meet-synthesis-agent/reports/final_experiment_report.md)

## ⏱️ Timing Analyst Agent: Timing-Driven RTL Optimization

Can an AI agent use real static timing analysis feedback to identify a critical path, restructure RTL, and iteratively improve timing under a fixed clock target? This experiment explores that question with a 16-bit registered ALU, Verilator lint, Icarus Verilog simulation, Yosys technology mapping, a genuine SKY130 HD Liberty timing library, and OpenSTA.

The agent first evaluates a relaxed 10 ns clock, then analyzes the design under a tight 4 ns (250 MHz) target. It inspects actual timing paths and slack, proposes RTL alternatives, and repeats lint, functional simulation, synthesis, and STA for each candidate. The specification, testbench, and timing constraint remain fixed; timing violations cannot be hidden by relaxing constraints or adding unjustified exceptions.

**Measured outcome:** at 4 ns, the original RTL had −1.36 ns slack. The first optimized version reached −1.06 ns. A later autonomous search evaluated eight more candidates and achieved a best slack of **−0.22 ns** (candidate 6, tied by candidate 8). All eight recorded candidates passed lint and functional simulation, but **none achieved timing closure**. Best mapped area increased from 3827.42 to 3894.99 µm² (+1.8%) relative to the original. These are pre-layout cell-based STA results, not routed or signoff timing.

- [Timing Analyst Agent project guide](meet-timing-analyst-agent/README.md)
- [Original vs first optimized comparison](meet-timing-analyst-agent/comparison/results_table.md)
- [Autonomous candidate results](meet-timing-analyst-agent/comparison/autonomous_optimization_results.md)
- [Final optimization report](meet-timing-analyst-agent/docs/autonomous_optimization_final_report.md)
- [Original RTL](meet-timing-analyst-agent/rtl/original/alu_original.v)
- [Best candidate 6 RTL](meet-timing-analyst-agent/rtl/iteration_2/alu_candidate_6.v)
- [Timing and synthesis reports](meet-timing-analyst-agent/reports)
- [SKY130 Liberty setup notes](meet-timing-analyst-agent/docs/sky130_liberty_installation.md)

The key takeaway: timing reports can guide measurable AI-assisted optimization, but improved slack is not timing closure. Engineering review must still consider constraints, verification scope, and physical-design limitations.

## 🧰 Technologies

- Claude Code — agent runtime, file/tool interaction and iterative engineering
- VLSI-agkit — VLSI-focused skills/workflows
- Verilog and SystemVerilog — RTL and testbench source
- Verilator — RTL linting
- Icarus Verilog / VVP — HDL compilation and simulation
- Yosys — RTL synthesis and generic logic optimization
- ABC — logic optimization/mapping integrated into Yosys
- GTKWave — VCD waveform viewing
- UVM 1.2 — structured verification environment in the arbiter exercise
- Vivado 2024.2 / xsim — explored for UVM simulation; integration remains an open issue

## 🧠 Engineering Principles

- Specification-driven work and traceable requirements
- Read and follow relevant agent-kit skill instructions where documented
- Independent validation rather than assuming generated RTL is correct
- Human review of AI-generated designs, tests and reports
- Evidence-based status: no invented PASS, coverage, proof or physical-design claims
- Reproducible prompts, source files, commands and logs
- Clear disclosure of tool limitations and incomplete flows

## 🔄 Typical Agent-Assisted Engineering Loop

```mermaid
flowchart TD
    A[Engineer defines task and constraints] --> B[Agent reads specification and kit instructions]
    B --> C[Plan architecture or verification / synthesis strategy]
    C --> D[Generate source, scripts and documentation]
    D --> E[Run available EDA checks and inspect logs]
    E --> F{Issues or tool feedback?}
    F -->|Yes| G[Analyze and refine]
    G --> D
    F -->|No / checks complete| H[Summarize artifacts, evidence and limitations]
    H --> I[Human engineering review]
```

## 🙏 Acknowledgement

This portfolio uses [VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit), created by [Kishore Damam](https://github.com/KishoreDamam). Thanks to Kishore for sharing the kit and its VLSI-focused agent workflows. The kit remains its author's work; this repository documents independent experiments using it.

## 🔭 Future Work

Further projects will explore RTL optimization comparisons, simulator integration, practical agent-to-EDA workflows and additional VLSI agent roles. Any future experiment will be documented separately with its own evidence and limitations.

⭐ Feedback and suggestions are welcome.


## ⏱️ Timing Analyst Agent — Timing-Driven RTL Optimization

Can an AI agent use a real static timing report to identify a critical path, redesign RTL, and iteratively improve timing under a fixed clock target? This experiment explores that question with a 16-bit registered ALU and an open-source flow: Verilator lint, Icarus Verilog simulation, Yosys technology mapping, genuine SKY130 HD Liberty timing data, and OpenSTA static timing analysis.

The workflow begins with a relaxed 10 ns timing check, then challenges the design with a tight 4 ns (250 MHz) clock. The agent reads actual STA paths and slack, proposes RTL alternatives, and re-runs lint, functional simulation, synthesis, and STA for each candidate—without changing the specification, testbench, or timing constraint to hide failure.

**Measured outcome:** original slack at 4 ns was −1.36 ns. The first optimized RTL reached −1.06 ns; in a later autonomous eight-candidate search, the best result reached **−0.22 ns**. All eight candidates passed recorded lint and functional simulation checks, but **none achieved timing closure**. Best mapped area rose from 3827.42 to 3894.99 µm² (+1.8%) versus the original. These are pre-layout cell-based STA results, not routed/signoff timing.

- [Timing Analyst Agent project README](meet-timing-analyst-agent/README.md)
- [Autonomous iteration results](meet-timing-analyst-agent/comparison/autonomous_optimization_results.md)
- [Original vs first optimized comparison](meet-timing-analyst-agent/comparison/results_table.md)
- [Final iteration-2 report](meet-timing-analyst-agent/docs/autonomous_optimization_final_report.md)
- [Original RTL](meet-timing-analyst-agent/rtl/original/alu_original.v)
- [Best iteration-2 candidate 6](meet-timing-analyst-agent/rtl/iteration_2/alu_candidate_6.v)
- [Raw timing/synthesis reports](meet-timing-analyst-agent/reports)
- [SKY130 Liberty setup and source notes](meet-timing-analyst-agent/docs/sky130_liberty_installation.md)

The experiment's main lesson: an agent can use EDA feedback to make measurable progress, but better slack is not the same as timing closure—and an engineer still needs to assess constraints, coverage, architecture, and physical-design limitations.
