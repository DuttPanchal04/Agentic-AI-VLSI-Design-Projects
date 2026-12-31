# Agent/Skill Tracking — Meet the Timing Analyst AI Agent

Experiment: 16-bit registered ALU, tight-timing STA, agent-driven optimization.
Repo: VLSI-agkit (`/home/duttpanchal04/vlsi_ai_agent_work/.agent`)
Experiment dir: `meet-timing-analyst-agent/`
Date: 2026-12-30 · All work done with open-source tools only (Yosys 0.9, OpenSTA 2.0.17, Icarus 11.0, Verilator 4.038) and a genuine SKY130 HD Liberty timing library. No results fabricated.

## Status key

- `Planned` = discovered & read, will be applied in execution
- `Applied` = instructions followed during a completed stage
- `Skipped` = discovered but not applicable (reason noted)

## Discovered agents and skills (VLSI-agkit) — execution status

| Agent/Skill Name | Exact File Path | Instructions Read | Workflow Applied | Evidence | Status |
|---|---|---|---|---|---|
| timing-analyst (agent) | `.agent/agents/timing-analyst.md` | Yes | STA diagnosis + optimization proposal from real OpenSTA reports | agent_output/timing_analysis.md; rtl/optimized/alu_optimized.v | Applied |
| rtl-designer (agent) | `.agent/agents/rtl-designer.md` | Yes | ALU RTL generation (original + optimized) | rtl/original/alu_original.v; rtl/optimized/alu_optimized.v; agent_output/rtl_design_rationale.md | Applied |
| sta (workflow) | `.agent/workflows/sta.md` | Yes | STA report reading, violation classification, re-verification | scripts/timing.tcl; reports/baseline_timing/; reports/optimized_timing/ | Applied |
| synthesize (workflow) | `.agent/workflows/synthesize.md` | Yes | Yosys synthesis + QoR check | scripts/synthesis.ys; reports/synthesis/ | Applied |
| verify (workflow) | `.agent/workflows/verify.md` | Yes | Lint + functional simulation | validation/; scripts/ | Applied |
| sta (skill) | `.agent/skills/sta/SKILL.md` | Yes | Slack equation, report_timing fields, fix tiers, validation gates | agent_output/timing_analysis.md; comparison/results_table.md | Applied |
| timing-constraints (skill) | `.agent/skills/timing-constraints/SKILL.md` | Yes | SDC authoring, create_clock, I/O delays, exceptions | constraints/timing.sdc | Applied |
| synthesis-guidelines (skill) | `.agent/skills/synthesis-guidelines/SKILL.md` | Yes | Synthesis-friendly RTL, QoR, fix order (pipeline > pre-reg > retime) | rtl/; scripts/synthesis.ys; reports/synthesis/ | Applied |
| clean-rtl (skill) | `.agent/skills/clean-rtl/SKILL.md` | Yes | Naming, always_ff/always_comb, latch prevention, reset style | rtl/original/alu_original.v; rtl/optimized/alu_optimized.v | Applied |
| systemverilog-coding (skill) | `.agent/skills/systemverilog-coding/SKILL.md` | Yes | logic type, always_ff/always_comb, default assignment | RTL written in Verilog-2001 (`wire`/`reg`/`always @*`) because Yosys 0.9 rejects SystemVerilog `logic`/`always_ff`; hygiene rules followed | Applied |

## Skills available but NOT needed for this experiment (out of scope)

- axi-protocols, clock-domain-crossing, dft-patterns, formal-verification, fsm-design, ip-reuse, low-power-design, plan-writing, quartus-flow, synopsys-flow, tcl-scripting, uvm-coding, vivado-flow, waveform-debugging, brainstorming, cadence-flow
- Reason: single-clock registered ALU, no CDC, no FSM, no UVM, no physical design, no vendor flow (open-source tools only).

## Agent definition files inspected

- `.agent/agents/timing-analyst.md` — STA & CDC expert; skills: sta, timing-constraints, clock-domain-crossing
- `.agent/agents/rtl-designer.md` — RTL design expert; skills: clean-rtl, systemverilog-coding, fsm-design, axi-protocols
- `.agent/agents/synthesis-engineer.md` — synthesis lead (consulted via synthesize workflow)
- `.agent/agents/verification-engineer.md` — verification lead (consulted via verify workflow)

## Workflow files inspected

- `.agent/workflows/sta.md` — lead agent timing-analyst; required skills sta + timing-constraints
- `.agent/workflows/synthesize.md` — lead agent synthesis-engineer; required skills synthesis-guidelines + timing-constraints
- `.agent/workflows/verify.md` — lead agent verification-engineer

## SKILL.md files inspected (full read)

- `.agent/skills/sta/SKILL.md`
- `.agent/skills/timing-constraints/SKILL.md`
- `.agent/skills/synthesis-guidelines/SKILL.md`
- `.agent/skills/clean-rtl/SKILL.md`
- `.agent/skills/systemverilog-coding/SKILL.md`
- `.agent/skills/sta/references/setup-hold-equations.md` (slack equation, worked example)
- `.agent/skills/sta/examples/pipelined_alu/` (reference: flat vs pipelined ALU, constraints.sdc, tb)

## Key tool chain records

- `scripts/sky130_fd_sc_hd__tt_025C_1v80.lib` — genuine SKY130 HD Liberty timing library, TT corner, 0.25C, 1.80V, ~12.7 MB, 452 cells, 2684 cell_rise/cell_fall arcs, 69 clocked_on FFs. Source: public VSD/praharshapm repo; no license header in file — verify before production use. See docs/sky130_liberty_installation.md.
- `scripts/synthesis.ys` — Yosys 0.9 flow: read → hierarchy → proc → fsm → opt → memory → techmap → opt -fast → dfflibmap → abc → clean → stat → write mapped netlist.
- `scripts/timing.tcl` — OpenSTA 2.0.17 driver: read_liberty, read_verilog, link_design $TOP_MODULE, check_setup, report_clock_properties, source SDC, report_checks, find_timing -full_update. CLOCK_PERIOD/REPORT_DIR/NETLIST/TOP_MODULE/LIB overridable via environment.
- `constraints/timing.sdc` — create_clock -period $CLOCK_PERIOD, uncertainty 0.10 ns setup / 0.05 ns hold, input/output delays on a/b/op/result (clk excluded).

## Experiment results (measured)

| Metric | Original ALU | Optimized ALU |
|---|---|---|
| Icarus functional TB | PASS, 15 checks, 0 errors | PASS, 15 checks, 0 errors |
| Verilator lint (-Wall) | Clean | Clean |
| Mapped cells | 535 instances, 43 types | 532 instances, 44 types |
| Flip-flops (dfxtp_1) | 51 | 51 |
| Mapped area | 3827.42 | 3862.45 (+0.9%) |
| STA @10 ns slack | +4.64 ns MET | — |
| STA @4 ns slack | −1.36 ns VIOLATED | −1.06 ns VIOLATED |
| Worst-path arrival @4 ns | 5.19 ns | 4.84 ns (−0.35 ns) |
| Timing closure @4 ns | Not met | Not met |

Full measured-vs-derived table: `comparison/results_table.md`.

## Compliance summary

- Strict rule "never fabricate timing/area/simulation results": **complied** — all numbers copied from tool logs.
- Strict rule "never overwrite original RTL during optimization": **complied** — rtl/original/alu_original.v is intact; optimized version is a separate file.
- Strict rule "same tight constraint for original vs optimized": **complied** — both analyzed at CLOCK_PERIOD=4.0 ns.
- Strict rule "open-source tools only": **complied** — no paid EDA or proprietary AI APIs used.
- Honest outcome: optimization improved slack from −1.36 ns to −1.06 ns but did **not** achieve timing closure at 4 ns; documented as not met (not claimed).

## Deliverables completed

- comparison/results_table.md
- docs/sky130_liberty_installation.md
- README.md (project README incl. SKY130 setup instructions)
- execution_summary.md (25 items, all measured)
- newsletter_summary_silicon_diaries.md
- screenshots/ — reserved; no screenshots captured (raw terminal logs are the evidence)
