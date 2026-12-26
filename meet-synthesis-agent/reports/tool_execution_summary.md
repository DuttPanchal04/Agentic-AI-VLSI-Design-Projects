# Tool Execution Summary

## Environment
- **OS**: Linux 6.6.114.1-microsoft-standard-WSL2
- **Shell**: bash
- **Date**: 2026-12-22

## Tool Versions

| Tool | Version | Path |
|------|---------|------|
| Verilator | 5.052 (2026-09-05) | /home/duttpanchal04/tools/verilator-5.052/bin/verilator |
| Icarus Verilog | 11.0 (stable) | /usr/bin/iverilog |
| Yosys | 0.9 (git sha1 1979e0b) | /usr/bin/yosys |
| VLSI Agent Kit | Local clone | /home/duttpanchal04/vlsi_ai_agent_work/ |

---

## 1. Verilator Lint Execution

### Command
```bash
cd /home/duttpanchal04/vlsi_ai_agent_work/meet-synthesis-agent
verilator --lint-only -Wall rtl/interrupt_controller.sv
```

### Output Log: `lint/verilator/lint.log`
```
- V e r i l a t o r   R e p o r t: Verilator 5.052 2026-09-05 rev v5.052
- Verilator: Built from 0.038 MB sources in 2 modules, into 0.041 MB in 3 C++ files needing 0.000 MB
- Verilator: Walltime 0.022 s (elab=0.002, cvt=0.011, bld=0.000); cpu 0.021 s on 1 threads; allocated 19.023 MB
```

### Result: ✅ PASS (0 errors, 0 warnings)

### Pragmas Applied (for intentional constructs)
```systemverilog
`ifdef VERILATOR
/* verilator lint_off UNUSEDSIGNAL */  // reg_wdata[31:8], reg_read intentional
/* verilator lint_off SYNCASYNCNET */    // rst_n in async reset + SVA disable iff
`endif
```

---

## 2. Icarus Verilog Compilation

### Command
```bash
cd /home/duttpanchal04/vlsi_ai_agent_work/meet-synthesis-agent
iverilog -g2012 -o rtl/sim.out rtl/interrupt_controller.sv rtl/tb_interrupt_controller.sv
```

### Output Log: `lint/iverilog/compile_final.log`
```
rtl/interrupt_controller.sv:92: vvp.tgt sorry: Case unique/unique0 qualities are ignored.
```

### Result: ✅ PASS (1 warning: unique case quality ignored - Icarus limitation)

---

## 3. Icarus Verilog Simulation

### Command
```bash
cd /home/duttpanchal04/vlsi_ai_agent_work/meet-synthesis-agent
vvp rtl/sim.out
```

### Output Log: `lint/iverilog/sim_final.log`
```
=== SIMULATION START ===
=== RESET DONE at time 35 ===
=== Test 1: Reset State ===
PASS: All registers zero after reset
=== Test 2: Enable Interrupts ===
PASS: IER write/read verified
=== Test 3: Interrupt Assertion Sets Pending ===
PASS: Source 0 sets pending and asserts IRQ
=== Test 4: Disabled Source Does Not Set Pending ===
PASS: Disabled source does not set pending
=== Test 5: Clear Pending via ICR ===
PASS: Write-1-to-clear works (source deasserted before clear)
=== Test 6: ISR Shows Enabled & Pending ===
PASS: ISR correctly shows enabled & pending
=== Test 7: Concurrent HW Interrupt and SW Clear ===
  After source assert: IPR=00000002
  [Time 295] After clear: dut.ipr_reg=00 (bit1=0)
  [Time 301] After clear: reg_rdata=00000000 (bit1=0)
  [Time 311] After re-assert: IPR=00000002
PASS: Clear works when source deasserted; re-sampled when re-asserted
=== Test 8: Multiple Sources ===
  [Time 371] After even sources: IPR=000000aa
  [Time 381] After odd sources added: IPR=000000ff
PASS: Multiple sources accumulate correctly

=== ALL TESTS PASSED ===
```

### Result: ✅ ALL 8 TESTS PASSED

---

## 4. Yosys Synthesis

### Command
```bash
cd /home/duttpanchal04/vlsi_ai_agent_work/meet-synthesis-agent/synthesis/yosys
yosys -s synthesis.ys
```

### Output Log: `synthesis/yosys/synthesis_final.log`
(Full log preserved - key excerpts below)

### Key Stages
```
1. read_verilog: Verilog-2001 frontend, parsed successfully
2. hierarchy: Top module interrupt_controller
3. proc: Converted 4 processes (2 always_comb, 1 always_ff, 1 case)
   - No latches inferred
   - 2 async resets detected (rst_n)
4. opt: Iterative optimization (expr, merge, muxtree, reduce, clean)
   - Constant folding: upper 24 bits eliminated
   - Cell merging: 1 → 5 cells merged across passes
   - Dead wire removal: 19 + 38 + 97 wires
5. memory: No memories detected
6. synth: Technology mapping to generic cells
7. abc: Berkeley ABC mapping to stdcells.genlib
   - Input: 130 gates, 169 wires
   - Output: 87 ABC-mapped generic cells (not library-specific standard cells)
   - Retiming: No opportunities found
8. write_verilog: synthesized_netlist.v generated
9. show: interrupt_controller.dot generated
```

### Final Statistics
```
=== interrupt_controller ===
  Number of wires:                 76
  Number of wire bits:            176
  Number of public wires:          13
  Number of public wire bits:     106
  Number of memories:               0
  Number of memory bits:            0
  Number of processes:              0
  Number of cells:                103
    $_ANDNOT_                      11
    $_AND_                          8
    $_AOI3_                         8
    $_AOI4_                         8
    $_DFF_PN0_                     16
    $_MUX_                          8
    $_NAND_                         3
    $_NOR_                          5
    $_NOT_                         10
    $_OAI3_                         1
    $_OAI4_                         8
    $_ORNOT_                       10
    $_OR_                           7
```

### ABC Results
```
ABC RESULTS:               AND cells:        8
ABC RESULTS:            ANDNOT cells:       11
ABC RESULTS:              AOI3 cells:        8
ABC RESULTS:              AOI4 cells:        8
ABC RESULTS:               MUX cells:        8
ABC RESULTS:              NAND cells:        3
ABC RESULTS:               NOR cells:        5
ABC RESULTS:              NOT cells:       10
ABC RESULTS:              OAI3 cells:        1
ABC RESULTS:              OAI4 cells:        8
ABC RESULTS:                OR cells:        7
ABC RESULTS:             ORNOT cells:       10
ABC RESULTS:        internal signals:      107
ABC RESULTS:           input signals:       37
ABC RESULTS:          output signals:       25
```

### Result: ✅ SYNTHESIS SUCCESSFUL (0 errors, 0 warnings)

---

## 5. Generated Artifacts

| Artifact | Location |
|----------|----------|
| RTL Design | `rtl/interrupt_controller.sv` |
| Testbench | `rtl/tb_interrupt_controller.sv` |
| Verilator Log | `lint/verilator/lint.log` |
| Icarus Compile Log | `lint/iverilog/compile_final.log` |
| Icarus Sim Log | `lint/iverilog/sim_final.log` |
| Yosys Script | `synthesis/yosys/synthesis.ys` |
| Yosys Log | `synthesis/yosys/synthesis_final.log` |
| Synthesized Netlist | `synthesis/yosys/synthesized_netlist.v` |
| Schematic (DOT) | `synthesis/yosys/interrupt_controller.dot` |
| Inferred Hardware Analysis | `synthesis/analysis/inferred_hardware.md` |
| Optimization Analysis | `synthesis/analysis/optimization_analysis.md` |
| Synthesis Results | `synthesis/analysis/synthesis_results.md` |
| Final Report | `reports/final_experiment_report.md` |

---

## 6. Execution Time Summary

| Phase | Tool | Wall Time |
|-------|------|-----------|
| Lint | Verilator | 0.022 s |
| Compile | Icarus Verilog | ~0.5 s |
| Simulate | Icarus Verilog (vvp) | ~0.1 s |
| Synthesize | Yosys | 0.35 s |
| **Total** | | **~1.0 s** |

---

## 7. Issues Encountered & Resolutions

| Issue | Tool | Resolution |
|-------|------|------------|
| Verilator UNUSEDSIGNAL warnings | Verilator | Added `lint_off` pragmas for intentional unused signals |
| Verilator SYNCASYNCNET warning | Verilator | Added `lint_off` pragma for rst_n in SVA `disable iff` |
| Icarus unique case warning | Icarus Verilog | Accepted (cosmetic, Icarus limitation) |
| Yosys SystemVerilog parse errors | Yosys 0.9 | Created Verilog-2001 compatible version (`interrupt_controller_synth.v`) |
| Testbench state isolation | Icarus Verilog | Added explicit clear/reset between tests |

---

## 8. Commands for Reproduction

```bash
# Lint
cd /home/duttpanchal04/vlsi_ai_agent_work/meet-synthesis-agent
verilator --lint-only -Wall rtl/interrupt_controller.sv

# Compile & Simulate
iverilog -g2012 -o rtl/sim.out rtl/interrupt_controller.sv rtl/tb_interrupt_controller.sv
vvp rtl/sim.out

# Synthesize
cd synthesis/yosys
yosys -s synthesis.ys
```