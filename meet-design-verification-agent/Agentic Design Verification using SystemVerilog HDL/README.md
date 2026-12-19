# 🧪 DV Agent Project 1 — SystemVerilog HDL Testbench + EDA Run

**4-bit Combinational ALU | Icarus Verilog | GTKWave | Claude Code**

This independent exercise demonstrates an end-to-end, lightweight agent-to-EDA workflow using conventional HDL simulation tools—without UVM, Vivado, or Verilator.

## 🎯 Objective

Use an AI verification agent to create a simple RTL/testbench example, invoke an HDL simulator from the terminal, evaluate self-checking results, preserve logs, and generate a VCD waveform for visual review.

## 🧩 DUT and Testbench

- **DUT:** 4-bit combinational ALU written in Verilog-2001.
- **Operations:** addition, subtraction, bitwise AND/OR/XOR/NOT, left shift and right shift.
- **Outputs:** 4-bit result, carry output and zero flag.
- **Testbench:** self-checking Verilog testbench with expected-result checking and summary reporting.
- **Simulation:** Icarus Verilog compiler and VVP runtime.
- **Waveform:** VCD output viewed in GTKWave.

The RTL and testbench are the implementation artifacts. Refer to the testbench and saved simulation log for the exact test list and actual result—this README does not substitute for execution evidence.

## 🔄 Demonstration Workflow

1. Give the agent a written ALU specification.
2. Ask it to create the RTL and testbench.
3. Inspect generated source and check tool availability.
4. Invoke Icarus Verilog to compile.
5. Run the compiled simulation with VVP.
6. Read the self-checking test output and diagnose failures.
7. Generate a VCD file.
8. Open the VCD in GTKWave for visual inspection.
9. Save a report, commands, logs and waveform.

This shows a practical agent/tool loop: **prompt → code → EDA command → log feedback → correction/validation → waveform artifact**.

## 📂 Files

- [rtl/alu_4bit.v](rtl/alu_4bit.v) — ALU RTL
- [tb/tb_alu_4bit.v](tb/tb_alu_4bit.v) — self-checking testbench
- [sim/Makefile](sim/Makefile) — build/run targets
- [sim/run_sim.sh](sim/run_sim.sh) — scripted simulation flow
- [sim/alu_sim](sim/alu_sim) — committed generated executable; normally regenerate locally
- [waves/alu_4bit.vcd](waves/alu_4bit.vcd) — waveform artifact
- [results/agent_workflow.md](results/agent_workflow.md) — workflow notes
- [results/simulation.log](results/simulation.log) — saved run output
- [screenshots/](screenshots/) — agent/tool workflow screenshots
- [prompt/Prompt.txt](prompt/Prompt.txt) — task prompt

## ▶️ Run

From this project directory, with Icarus Verilog and GTKWave installed:

```bash
make -C sim
# or inspect and run the project's script:
bash sim/run_sim.sh
```

Check the Makefile/script for the precise target and output locations. Rebuild the executable from source rather than relying on a precompiled binary when reproducing on another machine. GTKWave can open the generated VCD, for example:

```bash
gtkwave waves/alu_4bit.vcd
```

## 📊 Evidence and Scope

The repository includes source, scripts, a log and VCD. Confirm test totals and PASS/FAIL from the actual simulation log. Waveform screenshots illustrate viewing/debugging; they are not by themselves proof of complete functional coverage.

## 🙏 Credits

Workflow built using [Claude Code](https://docs.anthropic.com/en/docs/claude-code) and [VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit) by [Kishore Damam](https://github.com/KishoreDamam).
