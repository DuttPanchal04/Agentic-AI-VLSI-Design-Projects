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

## 🧭 Waveform Debugging Architecture and Agent Mindflow

### VCD analysis pipeline

```mermaid
flowchart LR
    V[VCD input trace] --> P[Parse header, timescale and signal IDs]
    P --> S[Extract value changes by timestamp]
    S --> T[Build signal / transition timeline]
    T --> A[Agent interprets observed behavior]
    A --> R[Structured analysis report]
    V --> G[GTKWave visualization]
    R --> H[Engineer cross-checks report against trace and RTL]
    G --> H
```

### Agent mindflow

```mermaid
flowchart TD
    A[Receive VCD and debug prompt] --> B[Inspect VCD structure and signal declarations]
    B --> C[Map signal identifiers to names]
    C --> D[Track inputs, outputs and time changes]
    D --> E[Compare observed behavior to expected operation]
    E --> F[Flag anomalies, missing context or uncertainty]
    F --> G[Write analysis report with evidence]
    G --> H[Open trace in GTKWave for human review]
    H --> I[Engineer validates conclusions against source and test context]
```

### Visual waveform evidence

The GTKWave screenshot below is from the supplied 8-bit ALU VCD. It gives a quick visual companion to the agent's text report.

![GTKWave waveform from supplied 8-bit ALU trace](Screenshots/open_gtkwave.png)

![Agent waveform analysis summary screenshot](Screenshots/waveform_debug_summary.png)

[Input VCD](Input/test_alu_8bit.vcd) · [Full analysis report](Output/vcd_analysis_summary.txt)

**Important:** the VCD report itself notes an initial TB/DUT input mismatch and that the trace appears truncated at the end. Treat analysis as an agent-generated interpretation and check findings against the actual RTL, testbench and simulation context before concluding a design bug.

## ⚠️ Scope and Evidence

This project analyzes an existing 8-bit ALU VCD. It does not generate the waveform from the arbiter UVM environment and must not be presented as evidence that the UVM simulation passed or that a design bug was confirmed. The report is an agent-produced interpretation of the supplied trace; engineering conclusions should be checked against the RTL, testbench and original simulation context.


## 📖 Related Newsletter

[Read the LinkedIn newsletter: Meet Design Verification AI Agent](https://www.linkedin.com/pulse/meet-design-verification-ai-agent-engineer-dutt-panchal-afw6f)

## 🙏 Credits

Workflow uses [Claude Code](https://docs.anthropic.com/en/docs/claude-code) and [VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit) by [Kishore Damam].
