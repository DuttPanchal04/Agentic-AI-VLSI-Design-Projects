# Results Summary

## Experiment: Agentic RTL Design & Synthesis of Programmable Interrupt Controller

---

## Quantitative Results

| Category | Metric | Value |
|----------|--------|-------|
| **RTL** | Lines of SystemVerilog | ~180 |
| | Parameters | 3 (NUM_SOURCES, ADDR_WIDTH, DATA_WIDTH) |
| | Registers | 2 (IER: 8b, IPR: 8b) |
| | Assertions | 5 (SVA, guarded) |
| **Lint** | Verilator Errors | 0 |
| | Verilator Warnings | 0 (after pragmas) |
| | Icarus Errors | 0 |
| | Icarus Warnings | 1 (unique case) |
| **Simulation** | Tests Passed | 8/8 |
| | Test Coverage Areas | Reset, R/W, Enable, Pending, Clear, ISR, Concurrency, Multi-source |
| **Synthesis** | Flip-Flops | 16 |
| | Internal Cells (Yosys) | 103 |
| | ABC Mapped Gates | 87 |
| | Logic Depth (IRQ) | ~4-5 gate levels |
| | Latches Inferred | 0 |
| | Combinational Loops | 0 |
| | Reset Coverage | 100% (16/16) |

---

## Qualitative Assessment

### RTL Quality: ✅ Excellent
- Clean `always_ff`/`always_comb` discipline
- No blocking in sequential, no non-blocking in combinational
- Full async reset coverage
- Default assignments prevent latches
- Parameterized for reusability
- SVA assertions for key properties

### Verification: ✅ Complete
- All functional requirements tested
- Edge cases covered (concurrent HW/SW, disabled sources)
- Self-checking testbench with assertions

### Synthesis: ✅ Successful
- Zero errors/warnings in Yosys
- Clean ABC mapping
- Optimal register count (16 FFs)
- Shallow logic depth
- No structural issues

---

## Netlist Structure Summary

```
interrupt_controller
├── ier_reg[7:0]     → 8× $_DFF_PN0_ (async reset)
├── ipr_reg[7:0]     → 8× $_DFF_PN0_ (async reset)
├── Address Decode   → Combinational (4 registers)
├── IRQ Output Tree  → 8× AND + OR reduction (AOI4/OAI4)
├── Per-Source Logic → 8× (OR + AND + AOI/OAI for clear)
└── Read Mux         → 4:1 with zero-padding
```

---

## Key Synthesis Statistics

| Metric | Pre-Opt | Post-Opt | Post-ABC |
|--------|---------|----------|----------|
| Cells | ~120 | 103 | 87 gates |
| FFs | 16 | 16 | 16 |
| Wires | ~200 | 176 | - |
| Unused Removed | - | 57 | 97 |

---

## Tool Versions Used

| Tool | Version |
|------|---------|
| Verilator | 5.052 |
| Icarus Verilog | 11.0 |
| Yosys | 0.9 (git 1979e0b) |
| VLSI Agent Kit | Local (GitHub: KishoreDamam/VLSI-agkit) |

---

## Reproducibility

All commands documented in `reports/tool_execution_summary.md`.
Scripts provided in `scripts/` directory.
Logs preserved in `lint/`, `synthesis/yosys/`.

---

## Conclusion

The experiment successfully demonstrates an **agentic RTL-to-synthesis workflow** using open-source tools:

1. **Requirement → Architecture** derived via structured analysis
2. **RTL Implementation** following `clean-rtl` + `systemverilog-coding` skills
3. **Quality Gates**: Verilator lint → Icarus compile → Simulation → Yosys synthesis
4. **Result**: Clean, synthesizable netlist (16 FFs + 87 gates) with full analysis

All steps used **free, open-source tools** with **no commercial dependencies**.