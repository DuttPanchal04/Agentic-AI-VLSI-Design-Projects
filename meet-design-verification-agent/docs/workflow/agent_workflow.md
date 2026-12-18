> 📌 **Project status:** The RTL-agent and DV-agent source/documentation phases have been completed as deliverables. The DV simulation/integration phase is still pending: Vivado/xsim and Verilator setup attempts encountered configuration/compatibility issues. No regression pass, measured coverage, formal proof, or final verification sign-off is claimed. The remaining simulator integration work is planned for a future project iteration.

# AI Agent Collaboration Workflow

## Overview
This document describes the **step-by-step process** used to build this project with two specialized AI agents from the **VLSI Agent Kit** working in **Claude Code**.

---

## Prerequisites

### Tools Required
| Tool | Version | Purpose |
|------|---------|---------|
| **VLSI Agent Kit** | v1.0+ | Agent/skill definitions (`vlsi-agkit init`) |
| **Claude Code** | Latest | AI agent runtime |
| **Vivado** | 2024.2+ | xsim simulation |

### Skills Used
| Skill | Agent | Purpose |
|-------|-------|---------|
| `clean-rtl` | RTL Designer | Coding style, lint compliance |
| `systemverilog-coding` | RTL Designer | SV best practices |
| `fsm-design` | RTL Designer | Three-process FSM pattern |
| `uvm-coding` | DV Engineer | UVM testbench structure |
| `formal-verification` | DV Engineer | SVA, formal properties |
| `waveform-debugging` | DV Engineer | Debug strategy |

---

## Phase 0: Project Setup (5 minutes)

### 0.1 Install VLSI Agent Kit
```bash
# In your workspace
npx @kishore-damam/vlsi-agkit init
# Select: Claude Code, roles: rtl-designer + verification-engineer
# Skills auto-selected via agent frontmatter
```

### 0.2 Verify Installation
```bash
vlsi-agkit list agents
# Should show: rtl-designer, verification-engineer, ...
vlsi-agkit list skills
# Should show: clean-rtl, fsm-design, uvm-coding, ...
```

### 0.3 Create Project Structure
```bash
mkdir -p meet_design_verification_agent/{design/rtl,verification/uvm,docs/{architecture,problem_statement,verification_plan,workflow},agent_outputs/{rtl_agent,dv_agent},scripts}
cd meet_design_verification_agent
```

---

## Phase 1: RTL Design Agent (30-60 minutes)

### 1.1 Launch RTL Designer Agent
```bash
# In Claude Code, the agent is invoked via its role
# The agent reads: problem statement → applies skills → produces RTL + docs
```

### 1.2 Provide Problem Statement
**Input to agent**: `docs/problem_statement/design_specification.md` (created manually or from template)

The agent receives:
- Interface specification table
- 6 behavioral requirements
- Design constraints
- Verification considerations (for context)

### 1.3 Agent Execution Steps

#### Step 1: Analyze Specification
- Parse interface signals
- Identify FSM needs (states, transitions)
- Note corner cases (backpressure, withdrawal, reset)
- Identify coding style requirements

#### Step 2: Apply Skills
| Skill | Application |
|-------|-------------|
| `fsm-design` | Three-process FSM, one-hot encoding, default-before-case |
| `clean-rtl` | `default_nettype none`, port naming/ordering, `logic` everywhere, async reset |
| `systemverilog-coding` | `always_ff`/`always_comb`, packed arrays, parameter validation |

#### Step 3: Generate RTL
**Output**: `design/rtl/rr_arbiter.sv`
- Parameterized module with `NUM_CLIENTS`
- 3-state FSM (IDLE, GRANT_0, GRANT_1)
- Registered outputs (1-cycle latency)
- Round-robin pointer (`rr_ptr`) advances on `grant_valid && grant_ready`
- Request register (`req_reg`) captures every cycle
- Inline SVA (translate_off/on)

#### Step 4: Generate Architecture Documentation
**Output**: `docs/architecture/architecture_notes.md`
- Block diagram (ASCII)
- FSM state diagram (ASCII)
- State transition table
- Design decision rationale (7 decisions)
- Timing diagrams (3 scenarios)
- Verification considerations

#### Step 5: Generate Design Reasoning
**Output**: `agent_outputs/rtl_agent/design_reasoning.md`
- Why three-process FSM (vs alternatives)
- State encoding choice rationale
- RR pointer design details
- Request registration during stall rationale
- Coding style compliance checklist (3 skills)
- Corner case handling table
- Verification strategy (architecture-level)
- Synthesis expectations

### 1.4 Human Review Checklist
- [ ] RTL compiles without errors (lint/syntax)
- [ ] All spec requirements addressed in RTL
- [ ] Coding style matches `clean-rtl`/`systemverilog-coding`
- [ ] Architecture notes match implementation
- [ ] Inline SVA covers key protocol checks

---

## Phase 2: Verification Agent (60-90 minutes)

### 2.1 Launch Verification Engineer Agent
**Input to agent**: 
- RTL (`design/rtl/rr_arbiter.sv`)
- Design specification (`docs/problem_statement/design_specification.md`)
- Architecture notes (`docs/architecture/architecture_notes.md`)
- RTL agent reasoning (`agent_outputs/rtl_agent/design_reasoning.md`)

### 2.2 Agent Execution Steps

#### Step 1: Analyze RTL & Specification
- Extract interface signals from RTL
- Map spec requirements to verification objectives
- Identify corner cases from architecture notes
- Note FSM states/transitions for coverage

#### Step 2: Apply Skills
| Skill | Application |
|-------|-------------|
| `uvm-coding` | UVM component hierarchy, factory, config_db, TLM |
| `formal-verification` | SVA assertions, cover properties, formal-ready properties |
| `waveform-debugging` | Signal hierarchy, selective dumping, debug strategies |

#### Step 3: Generate Interface with SVA
**Output**: `verification/uvm/rr_arbiter_if.sv`
- Modports: `dut_port`, `drv_port`, `mon_port`
- Clocking blocks with proper skew
- **26 SVA assertions**: 10 safety + 1 liveness + 16 cover
- Helper tasks for testbench

#### Step 4: Generate Sequence Item
**Output**: `verification/uvm/rr_arbiter_seq_item.sv`
- Fields: `req`, `grant_ready`, `grant_valid`, `grant`, `stall_cycles`, `is_reset`
- Weighted constraints matching spec scenarios
- UVM field macros, `convert2string`, `do_copy`, `do_compare`

#### Step 5: Generate UVM Components (in dependency order)
1. `rr_arbiter_sequencer.sv` — Standard UVM sequencer
2. `rr_arbiter_driver.sv` — Drives req/grant_ready, handles stall_cycles, reset
3. `rr_arbiter_monitor.sv` — Dual analysis ports (`ap_item`, `ap_output`)
4. `rr_arbiter_agent.sv` — Active/passive mode, config_db for interfaces
5. `rr_arbiter_scoreboard.sv` — Dual TLM FIFO + reference model (mirrors DUT FSM)
6. `rr_arbiter_coverage.sv` — 11 covergroups with key crosses (fairness, stall×req)
7. `rr_arbiter_env.sv` — Integrates agent+scoreboard+coverage

#### Step 6: Generate Tests
**Output**: `verification/uvm/rr_arbiter_base_test.sv`
- Base test with common reset, topology print
- `rr_arbiter_base_sequence` for inheritance

**Output**: `verification/uvm/rr_arbiter_directed_test.sv` (15 tests)
| Test | Spec Requirement |
|------|------------------|
| `single_client_0_test` | Single request grant |
| `single_client_1_test` | Single request grant |
| `simultaneous_req_test` | Round-robin fairness |
| `backpressure_test` | Backpressure handling |
| `reset_idle_test` | Reset in idle |
| `reset_grant_test` | Reset during grant |
| `reset_stall_test` | Reset during stall |
| `withdrawal_during_stall_test` | Req withdrawal during hold |
| `assert_ungranted_during_stall_test` | Other client asserts |
| `simul_assert_withdraw_test` | Simultaneous change |
| `repeated_cycles_test` | Repeated arbitration |
| `long_backpressure_test` | Extended stall |
| `rapid_changes_test` | Stress transitions |
| `grant_ready_toggle_test` | Ready toggling |
| `idle_test` | Extended idle |

**Output**: `verification/uvm/rr_arbiter_random_test.sv` (5 test classes)
| Test | Sequence | Focus |
|------|----------|-------|
| `random_test` | `random_sequence` | General |
| `stress_test` | `stress_sequence` | Heavy backpressure |
| `fairness_test` | `fairness_sequence` | Simultaneous req |
| `reset_heavy_test` | `reset_heavy_sequence` | Frequent resets |
| `long_run_test` | `long_run_sequence` | Coverage closure |

#### Step 7: Generate Top-Level Testbench
**Output**: `verification/uvm/rr_arbiter_top.sv`
- Clock/reset generation
- DUT + interface instantiation
- UVM config_db setup
- Waveform dumping (VCD + timeout)

#### Step 8: Generate Verification Plan
**Output**: `docs/verification_plan/verification_plan.md`
- Requirement traceability matrix (49 rows)
- Test scenarios (directed + randomized)
- SVA assertions table (26)
- Cover properties table (16)
- Functional coverage plan (11 covergroups)
- Code coverage targets (100%)
- Formal verification scope (6 properties)
- Testbench architecture diagram
- Regression modes (smoke/nightly/full/coverage)
- Risk assessment (7 risks)
- Deliverables checklist
- Schedule (5 days)

#### Step 9: Generate Verification Reasoning
**Output**: `agent_outputs/dv_agent/verification_reasoning.md`
- Architecture decisions (UVM structure, interface, seq_item, scoreboard, coverage)
- Test strategy (directed + randomized)
- Assertion coverage details
- Debug & waveform strategy
- Risk analysis table
- Formal verification readiness
- Expected results criteria
- Known limitations

#### Step 10: Generate Simulation Script
**Output**: `scripts/run_simulation.tcl`
- Parameterized: test name, seed, coverage, GUI mode
- Non-project mode xsim flow
- Automatic results copying to `results/`

### 2.3 Human Review Checklist
- [ ] All UVM components compile (no elaboration errors)
- [ ] Interface connects to DUT correctly
- [ ] Scoreboard reference model matches DUT FSM exactly
- [ ] Covergroups cover all spec scenarios
- [ ] SVA assertions match spec requirements
- [ ] Tests cover all 49 traceability matrix rows
- [ ] Simulation script runs without manual intervention

---

## Phase 3: Integration & Simulation (30-60 minutes)

### 3.1 Compile & Elaborate
```bash
# Quick compile check
vivado -mode batch -source scripts/run_simulation.tcl -tclargs -test rr_arbiter_single_client_0_test -seed 1 -compile_only
```

### 3.2 Run Smoke Tests
```bash
# Run 3 quick tests
for test in rr_arbiter_single_client_0_test rr_arbiter_single_client_1_test rr_arbiter_reset_idle_test; do
  vivado -mode batch -source scripts/run_simulation.tcl -tclargs -test $test -seed 1
done
```

### 3.3 Run Full Directed Regression
```bash
# All 15 directed tests
for test in \
  rr_arbiter_single_client_0_test rr_arbiter_single_client_1_test \
  rr_arbiter_simultaneous_req_test rr_arbiter_backpressure_test \
  rr_arbiter_reset_idle_test rr_arbiter_reset_grant_test \
  rr_arbiter_reset_stall_test rr_arbiter_withdrawal_during_stall_test \
  rr_arbiter_assert_ungranted_during_stall_test rr_arbiter_simul_assert_withdraw_test \
  rr_arbiter_repeated_cycles_test rr_arbiter_long_backpressure_test \
  rr_arbiter_rapid_changes_test rr_arbiter_grant_ready_toggle_test \
  rr_arbiter_idle_test; do
  vivado -mode batch -source scripts/run_simulation.tcl -tclargs -test $test -seed 1
done
```

### 3.4 Run Randomized Tests
```bash
# 5 random test classes, 2 seeds each = 10 runs
for test in rr_arbiter_random_test rr_arbiter_stress_test rr_arbiter_fairness_test rr_arbiter_reset_heavy_test; do
  for seed in 42 123; do
    vivado -mode batch -source scripts/run_simulation.tcl -tclargs -test $test -seed $seed
  done
done

# Long run for coverage closure (1 seed)
vivado -mode batch -source scripts/run_simulation.tcl -tclargs -test rr_arbiter_long_run_test -seed 789
```

### 3.5 Check Results
```bash
# Check logs for PASS/FAIL
grep -r "PASSED\|FAILED\|UVM_ERROR\|UVM_FATAL" results/logs/

# Check coverage reports
ls results/coverage/*.html
```

### 3.6 Debug Failures (if any)
**Per `waveform-debugging` skill:**
1. **Hypothesis first**: "Grant not held during backpressure"
2. **Binary search**: Enable selective DUT dump → find divergence cycle
3. **Reverse trace**: Failed assertion → grant output → FSM → next-state → inputs
4. **Good vs Bad**: Compare passing seed waveform at same cycle

---

## Phase 4: Sign-off (15 minutes)

### 4.1 Verification Sign-off Checklist
| Criterion | Target | Actual | Status |
|-----------|--------|--------|--------|
| Directed tests passing | 15/15 | | ☐ |
| Random seeds passing | 10/10 | | ☐ |
| SVA assertion failures | 0 | | ☐ |
| Functional coverage | >90% | | ☐ |
| Code coverage (line/branch/toggle/FSM) | 100% | | ☐ |
| Scoreboard failures | 0 | | ☐ |
| Formal properties proven | 6/6 | | ☐ (planned) |

### 4.2 Generate Final Report
Create `docs/verification_summary/final_report.md`:
- Test results summary table
- Coverage summary (functional + code)
- Assertion coverage
- Bugs found/fixed (if any)
- Remaining limitations
- Sign-off decision

### 4.3 Archive Results
```bash
# Package results for record
tar -czf results_$(date +%Y%m%d).tar.gz results/
```

---

## Agent Communication Patterns

### Shared Context via Documentation
```
RTL Agent                    DV Agent
     │                          │
     ├─→ design_specification.md ←┤
     ├─→ architecture_notes.md  ←┤
     ├─→ design_reasoning.md    ←┤
     │                          │
     └─→ RTL (rr_arbiter.sv) ──────→ UVM TB + Verification Plan
```

### Key Handoff Artifacts
| From RTL Agent | To DV Agent | Purpose |
|----------------|-------------|---------|
| `design/rtl/rr_arbiter.sv` | DUT for testbench | Synthesizable RTL |
| `docs/architecture/architecture_notes.md` | FSM, corner cases | Architecture understanding |
| `agent_outputs/rtl_agent/design_reasoning.md` | Design intent | Coding style, corner case handling |

### DV Agent → RTL Agent (Feedback Loop)
| From DV Agent | To RTL Agent | Purpose |
|---------------|--------------|---------|
| SVA assertion failures | RTL bug fixes | Protocol violations |
| Coverage holes | RTL stimulus hints | Unreachable states |
| X-propagation | Reset/init fixes | Unknown outputs |

---

## Tools & Commands Reference

### VLSI Agent Kit CLI
```bash
vlsi-agkit init                    # Interactive project setup
vlsi-agkit list agents             # Show available agents
vlsi-agkit list skills             # Show available skills
vlsi-agkit skill <name>            # View skill content
vlsi-agkit agent <name>            # View agent definition
vlsi-agkit verify                  # Run make verify (SV examples)
```

### Simulation Commands
```bash
# Single test
vivado -mode batch -source scripts/run_simulation.tcl -tclargs -test <TEST> -seed <SEED>

# With GUI
vivado -mode gui -source scripts/run_simulation.tcl -tclargs -test <TEST> -seed <SEED> -gui

# Compile only
vivado -mode batch -source scripts/run_simulation.tcl -tclargs -test <TEST> -seed <SEED> -compile_only
```

### Coverage Analysis
```bash
# Vivado coverage GUI
vivado -mode gui -source scripts/run_simulation.tcl -tclargs -test <TEST> -seed <SEED> -gui
# Then: Tools → Coverage → Open coverage database
```

---

## Lessons Learned

### What Worked Well
1. **Skill-driven agents** produce consistent, compliant code
2. **Documentation-first** (spec → arch → RTL) prevents rework
3. **Reasoning docs** capture AI decision rationale for human review
4. **Three-process FSM** pattern eliminates latch/glitch issues
5. **Interface-based SVA** enables reuse across simulation/formal

### Challenges & Solutions
| Challenge | Solution |
|-----------|----------|
| Vivado xsim UVM limitations | Use non-project mode, `-relax` elaboration |
| Coverage in xsim less comprehensive | Supplement with formal verification |
| Long simulation times for coverage | Use coverage-driven random (stop at 90%) |
| Agent context limits | Use reasoning docs as persistent handoff |

### Best Practices for Future Projects
1. **Start with spec document** — both agents need it
2. **Run lint/syntax check** after RTL generation
3. **Verify interface connection** before writing tests
4. **Build scoreboard reference model** from architecture notes (not RTL)
5. **Plan coverage crosses** early (fairness, stall×req, reset×state)
6. **Use selective waveform dumping** for debug iteration speed

---

## Extending This Workflow

### For Larger Designs
- Split RTL into multiple modules → multiple RTL agents
- Use `ip-reuse` skill for standard interfaces (AXI, APB)
- Hierarchical UVM environments with `uvm-coding` patterns

### For Formal Verification
- Export SVA from interface to JasperGold/VC Formal
- Add formal assumptions from `verification_reasoning.md`
- Prove 6 safety properties + 1 liveness

### For CI/CD
- Add GitHub Actions with `make verify`
- Nightly regression with multiple seeds
- Coverage threshold gates

---

## References

- [VLSI Agent Kit](https://github.com/kishore-damam/vlsi-agkit)
- [Claude Code](https://claude.com/claude-code)
- Skills: `clean-rtl`, `systemverilog-coding`, `fsm-design`, `uvm-coding`, `formal-verification`, `waveform-debugging`
- Project: `meet_design_verification_agent` (this repository)