# Environment and Tool Discovery

## Host
- OS: Linux 6.6.114.1-microsoft-standard-WSL2 (Ubuntu on WSL)
- Shell: bash
- Working tree: `/home/duttpanchal04/vlsi_ai_agent_work/linkedin_vlsi_agents/meet-timing-analyst-agent`
- VLSI-agkit repo: `/home/duttpanchal04/vlsi_ai_agent_work/.agent` (source of agents, skills, workflows)

## EDA tools actually available

| Tool | Path | Version | Notes |
|---|---|---|---|
| Yosys | `/usr/bin/yosys` | 0.9 (git sha1 1979e0b) | Synthesis only; ships synthesis-only `cells.lib` (no timing arcs) |
| OpenSTA | `/usr/bin/sta` | 2.0.17 | STA engine; requires a Liberty timing `.lib` (see blocker below) |
| Icarus Verilog | `/usr/bin/iverilog` | 11.0 (stable) | Functional simulation |
| Verilator | `/usr/bin/verilator` | 4.038 2020-07-11 rev v4.036-114-g0cd4a57ad | Linting |

## Standard-cell / timing libraries

| Library | Path | Timing info? | Usable for OpenSTA? |
|---|---|---|---|
| yosys_cells | `/usr/share/yosys/cells.lib` | No (ff/next_state only, no `cell_delay`/`cell_rise`/`setup`/`hold`) | No — synthesis mapping only |
| yosys_cells (oss-cad-suite) | `/home/duttpanchal04/oss-cad-suite/share/yosys/cells.lib` | No | No — synthesis mapping only |

## BLOCKER: no genuine Liberty timing library (STA workflow stopped)

No Liberty timing library (`.lib` with `cell_delay`, `cell_rise`/`cell_fall`, `setup`, `hold`, `clocked_on` timing arcs) exists anywhere on the system. A bounded search of `/usr/share/yosys`, `/home/duttpanchal04/oss-cad-suite/share/yosys`, and the home directory found only the three synthesis-only Yosys libraries above.

**Consequence (per strict execution rules):**
- OpenSTA 2.0.17 is installed but **cannot** perform setup/hold gate-level STA without a genuine timing `.lib`.
- **No actual STA reports exist** (no baseline, no tight-constraint, no WNS, no slack, no critical path, no timing violation numbers).
- A synthetic/representative `.lib` was NOT created and will NOT be created — fabricated timing models are prohibited.
- The gate-level STA workflow (Stage D, Stage G) is **stopped at this blocker**.

**What IS available (real tool output):**
- Yosys synthesis: cell counts, area estimate, logic structure, netlist (real).
- Verilator lint: clean (real).
- Icarus functional simulation: PASS (real).

**To resume STA:** a genuine, compatible open-standard Liberty timing library matching the Yosys-mapped netlist cells (AND2/OR2/XOR2/NOT2/MUX2/DFF2 equivalents, or the netlist re-mapped to a real library's cell names) is needed, then `scripts/timing.tcl` + `constraints/timing.sdc` can run against it.

## Tools unavailable

- Vivado (installed on Windows, not in Ubuntu) — not used; open-source tools only per experiment rules.
- PrimeTime / Tempus / Design Compiler / Genus — not installed.
- No signoff PDK or foundry timing deck.

## Commands verified

```bash
yosys -V        -> Yosys 0.9
sta --version   -> OpenSTA 2.0.17
iverilog -V     -> Icarus Verilog version 11.0
verilator --version -> Verilator 4.038
```
