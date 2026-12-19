# 🔎 DV Agent Project 3 — Waveform Debugging

**VCD Analysis | 8-bit ALU Example | GTKWave | Claude Code + VLSI-agkit**

This independent exercise demonstrates a waveform-debugging agent analyzing an existing simulation trace. It is separate from the plain HDL ALU testbench project and the UVM arbiter project.

## 🎯 Objective

Give the agent a VCD file and a focused task prompt. The agent reads the waveform data, identifies signal names and transitions, interprets the observed behavior, and writes a structured analysis report. GTKWave provides a visual view for human review.

## 🔄 Workflow

1. Provide the VCD waveform in the Input folder.
2. Ask the agent to read the waveform-debugging skill/workflow from VLSI-agkit.
3. Inspect the VCD header, timescale, signal identifiers and value changes.
4. Summarize input/output activity and timing relationships.
5. Explain behavior supported by the trace and flag anomalies or uncertainties.
6. Save the analysis report under Output.
7. Open the VCD in GTKWave and use screenshots for human visual review.

## 📁 Files

- [Input/test_alu_8bit.vcd](Input/test_alu_8bit.vcd) — supplied waveform input
- [Prompt/Prompt.txt](Prompt/Prompt.txt) — agent task instructions
- [Output/vcd_analysis_summary.txt](Output/vcd_analysis_summary.txt) — detailed waveform analysis
- [Screenshots/](Screenshots/) — GTKWave and agent workflow captures

## ⚠️ Scope and Evidence

This project analyzes an existing 8-bit ALU VCD. It does not generate the waveform from the arbiter UVM environment and must not be presented as evidence that the UVM simulation passed or that a design bug was confirmed. The report is an agent-produced interpretation of the supplied trace; engineering conclusions should be checked against the RTL, testbench and original simulation context.

## 🙏 Credits

Workflow uses [Claude Code](https://docs.anthropic.com/en/docs/claude-code) and [VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit) by [Kishore Damam].
