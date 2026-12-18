# 📈 Waveform Debugging Example

This directory contains a small VCD waveform and its corresponding analysis summary.

## 📄 Files

| File | Description |
|---|---|
| [test_alu_8bit.vcd](test_alu_8bit.vcd) | VCD trace for an 8-bit ALU example |
| [vcd_analysis_summary.txt](vcd_analysis_summary.txt) | Signal observations and analysis notes for that trace |

## ⚠️ Scope clarification

This is a **standalone 8-bit ALU waveform-analysis example**. It is not a waveform captured from the round-robin arbiter UVM testbench and must not be cited as evidence that the arbiter simulation completed.

The example demonstrates how a VCD can be inspected and how signal transitions can be related to expected behavior. Some opcode interpretations in the analysis are hypotheses and should be treated as such unless confirmed against the ALU specification and RTL.

## 🧭 Suggested review

1. Inspect the VCD signal declarations and timestamps.
2. Follow the input, control, and output transitions.
3. Compare observed outputs with the intended ALU operation.
4. Separate directly observed facts from hypotheses.
5. Avoid claiming a defect unless the design specification and implementation confirm it.

An arbiter-specific waveform should be added here only after a genuine arbiter simulation run produces one.

## 🔗 Related

- [DV project guide](../README.md)
- [Verification status](../results/verification_status.md)
