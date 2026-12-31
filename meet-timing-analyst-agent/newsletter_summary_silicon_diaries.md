# Newsletter Draft — "The Silicon Diaries" (LinkedIn)

## Meet the Timing Analyst AI Agent: can AI fix a timing violation it didn't write?

**TL;DR:** An AI agent designed a 16-bit ALU, found its own −1.36 ns setup violation at 250 MHz using real OpenSTA reports, rewrote the RTL based on that diagnosis, and cut the violation to −1.06 ns. Functional correctness stayed perfect (15/15 checks). Full timing closure? Not yet — and that's the honest part worth sharing.

---

### The experiment

I used the VLSI-agkit agent/skill framework to run a "Timing Analyst AI Agent" end-to-end:

1. **Generate RTL** — a 16-bit registered ALU (add/sub/and/or/xor/shl/shr/pass A), two-stage pipeline, synchronous active-high reset, 2-cycle latency.
2. **Verify it** — Verilator lint clean; Icarus testbench passes 15/15 checks (reset, all 8 ops, sequential behavior, latency, corner cases).
3. **Synthesize** — Yosys 0.9 mapped to a genuine SKY130 HD Liberty library (TT, 0.25C, 1.80V), 43–44 cell types, ~3.8k um².
4. **Time it** — OpenSTA 2.0.17 static timing analysis. At a relaxed 10 ns clock: slack +4.64 ns, met. At a tight 4 ns (250 MHz): **−1.36 ns, violated.**
5. **Diagnose** — the critical path runs through a deep opcode mux (a `nor4_1` cell alone takes 2.82 ns) plus a `mux2_1`, 13 logic levels flip-flop to flip-flop.
6. **Optimize** — flatten the mux by pre-computing all 8 operations in parallel, separate the add/sub carry chain from the mux select logic. Same interface, same reset, same 2-cycle latency. Original RTL never touched.
7. **Re-verify and re-time** — same 4 ns constraint, same tools.

### The real numbers (tool-generated, nothing faked)

| Metric | Before | After |
|---|---|---|
| Worst slack @4 ns | −1.36 ns VIOLATED | −1.06 ns VIOLATED |
| Data arrival @4 ns | 5.19 ns | 4.84 ns (−0.35 ns) |
| Critical path levels | 13 | 12 |
| Mapped area | 3827.42 | 3862.45 (+0.9%) |
| Functional TB | PASS 15/15 | PASS 15/15 |
| Verilator lint | Clean | Clean |

### The honest takeaway

The agent recovered roughly 22% of the timing violation, but **did not close timing at 250 MHz**. One optimization pass wasn't enough — closing the remaining −1.06 ns would need another architectural change (an extra pipeline stage, cell sizing, or a slower clock).

That's the point. AI agents are genuinely useful for RTL generation and timing-directed rework, but they're not a magic button. The best results come when the agent works from *actual* tool reports, not assumptions — and when a human keeps the "not yet" as visible as the win.

### Toolchain

Yosys 0.9 · OpenSTA 2.0.17 · Icarus Verilog 11.0 · Verilator 4.038 · SKY130 HD Liberty — all open source.

Full reproducible flow and reports: [repo path] `meet-timing-analyst-agent/`

#VLSI #DigitalDesign #STA #RTL #SKY130 #OpenSTA #AIAgents #Hardware #TheSiliconDiaries
