# Design Verification AI Agent Experiments

This folder brings together practical experiments exploring how an AI agent can assist with **RTL design verification**—from creating a testbench and running simulation to examining waveform activity and organizing verification artifacts.

The work is divided into focused exercises. Each subfolder has its own README describing its design/input, workflow, files, and evidence. The experiments demonstrate different verification tasks; they should not be interpreted as one combined verification run.

## Experiments

| Exercise | Design / Input | What It Demonstrates | Evidence / Status |
|---|---|---|---|
| [SystemVerilog HDL Verification](Agentic%20Design%20Verification%20using%20SystemVerilog%20HDL) | 4-bit combinational ALU | Testbench creation, simulator invocation, self-checking tests, simulation logs and VCD generation using Icarus Verilog | Open-source simulation artifacts are documented in the exercise folder |
| [SystemVerilog + UVM Verification](Agentic%20Design%20Verification%20using%20SystemVerilog%20and%20UVM) | 2-client round-robin arbiter with backpressure | Verification planning, UVM testbench architecture/source, scoreboard, assertions and coverage planning | UVM source and supporting artifacts completed; simulator integration remains unresolved |
| [AI Waveform Debugging](Agentic%20AI%20Waveform%20Debugging) | Supplied 8-bit ALU VCD | Waveform interpretation, signal activity and timing analysis, and structured debug reporting | Analysis and screenshots included; this is not waveform evidence from the arbiter exercise |

## How to Explore

1. Open the exercise folder that matches the verification task you want to review.
2. Read its README first for the design, scope, and workflow.
3. Inspect the prompts and generated source/testbench artifacts to understand the agent's inputs and outputs.
4. Review simulator logs, waveforms, screenshots, and reports where provided.
5. Check each exercise's stated status and limitations before drawing conclusions.

## Scope and Evidence

These are practical demonstrations of agent-assisted verification workflows, not claims that every exercise is fully integrated or signoff-ready. Simulation evidence, UVM integration status, and waveform provenance are reported separately in each exercise. A waveform analysis of a supplied VCD must not be treated as proof that another design or testbench passed simulation.

## Related Newsletter

[Read the LinkedIn newsletter: Meet Design Verification AI Agent](https://www.linkedin.com/pulse/meet-design-verification-ai-agent-engineer-dutt-panchal-afw6f)

## Credits

This repository documents learning experiments with open-source EDA tools and agentic AI workflows. Refer to the individual exercise READMEs for project-specific acknowledgements, source references, and tool details.
