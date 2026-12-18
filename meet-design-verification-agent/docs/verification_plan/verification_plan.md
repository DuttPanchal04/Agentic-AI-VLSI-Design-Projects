> ⚠️ **Execution status:** This is the verification plan and intended testbench strategy. The UVM source, assertion declarations, and coverage model have been generated, but the end-to-end simulator flow has not completed. Test counts in this document describe planned/generated test classes, not passing test results. Coverage percentages are targets, not measured results. Formal properties are candidates, not completed proofs.

# Verification Plan: 2-Client Round-Robin Request Arbiter

## 1. Overview

This document describes the verification plan for the **2-Client Round-Robin Request Arbiter with Backpressure Support**. The verification environment uses UVM 1.2 with SystemVerilog assertions (SVA) and functional coverage, targeting Vivado 2024.2 xsim.

### 1.1 DUT Specification Summary

| Feature | Description |
|---------|-------------|
| **Clients** | 2 (Client 0, Client 1) |
| **Arbitration** | Round-robin with initial client 0 priority |
| **Backpressure** | `grant_ready`/`grant_valid` handshake |
| **Reset** | Active-low asynchronous (`rst_n`) |
| **Clock** | Single clock domain |

### 1.2 Verification Objectives

1. **Functional Correctness**: All interface behaviors per specification
2. **Fairness**: Round-robin alternation under continuous competing requests
3. **Backpressure**: Grant holding, request registration during stall, correct pointer update
4. **Reset**: During idle, active grant, and stall conditions
5. **Corner Cases**: Request changes during stall, simultaneous assertion/withdrawal
6. **Coverage**: Functional coverage > 90%, Code coverage 100%

---

## 2. Requirement Traceability Matrix

| Spec Requirement | Test Type | Test Cases | Assertions | Coverage |
|------------------|-----------|------------|------------|----------|
| Single client request | Directed | `single_client_0_test`, `single_client_1_test` | A1, A2, A7, A8 | C1, C2 |
| Simultaneous requests | Directed | `simultaneous_req_test` | A1, A4, A5 | C3, C4, C5, C6 |
| Round-robin fairness | Directed + Random | `simultaneous_req_test`, `fairness_test` | A5 | C5, C6, Fairness cross |
| Backpressure (grant_ready=0) | Directed | `backpressure_test`, `long_backpressure_test` | A3, A4 | C12, C13, Stall duration |
| Grant held during stall | Directed | `backpressure_test` | A4 | C12, C13 |
| Request registration during stall | Directed | `assert_ungranted_during_stall_test` | A15 | C15 |
| Pointer advances on accept only | Directed + Random | `simultaneous_req_test`, `random_test` | A5 | C5, C6, Fairness cross |
| Request withdrawal during stall | Directed | `withdrawal_during_stall_test` | A14 | C14 |
| Simultaneous assert/withdraw | Directed | `simul_assert_withdraw_test` | A16 | C16 |
| Reset during idle | Directed | `reset_idle_test` | A8 | C10 |
| Reset during active grant | Directed | `reset_grant_test` | A8 | C8 |
| Reset during stall | Directed | `reset_stall_test` | A8 | C9 |
| Repeated arbitration cycles | Directed | `repeated_cycles_test` | A1, A5 | All |
| Rapid request changes | Directed | `rapid_changes_test` | A1, A2 | C1, C2 |
| Grant ready toggle | Directed | `grant_ready_toggle_test` | A4 | C12, C13 |
| Randomized stimulus | Random | `random_test`, `stress_test`, `long_run_test` | All | All |
| No X on outputs | SVA | All tests | A9 | - |
| One-hot grant | SVA | All tests | A1 | - |

---

## 3. Test Scenarios

### 3.1 Directed Tests (15 tests)

| Test Name | Description | Key Scenarios |
|-----------|-------------|---------------|
| `single_client_0_test` | Client 0 requests only | Basic grant, idle return |
| `single_client_1_test` | Client 1 requests only | Basic grant, idle return |
| `simultaneous_req_test` | Both clients request | Fairness alternation (10 cycles) |
| `backpressure_test` | grant_ready=0 stalls | Short/medium stall, req during stall |
| `reset_idle_test` | Reset in idle state | Reset recovery |
| `reset_grant_test` | Reset during active grant | Grant cleared, pointer reset |
| `reset_stall_test` | Reset during backpressure | Stall cleared, pointer reset |
| `withdrawal_during_stall_test` | Granted client withdraws req | Grant completes despite withdrawal |
| `assert_ungranted_during_stall_test` | Non-granted client asserts | Registered for next arbitration |
| `simul_assert_withdraw_test` | One withdraws, other asserts | Held grant completes, next grant correct |
| `repeated_cycles_test` | Multiple complete cycles | 5× full arbitration cycles |
| `long_backpressure_test` | 20-cycle stall | Multiple req changes during long stall |
| `rapid_changes_test` | 20 random single requests | Stress rapid transitions |
| `grant_ready_toggle_test` | Rapid ready toggle | 5× grant_ready 0→1→0 |
| `idle_test` | Long idle periods | 20-cycle idle between requests |

### 3.2 Randomized Tests (5 test classes)

| Test Class | Sequence | Focus | Transactions |
|------------|----------|-------|--------------|
| `random_test` | `random_sequence` | General functionality | 50-1000 |
| `stress_test` | `stress_sequence` | Heavy backpressure (60%) | 100-1000 |
| `fairness_test` | `fairness_sequence` | Simultaneous requests (70%) | 50-100 |
| `reset_heavy_test` | `reset_heavy_sequence` | Frequent resets (10%) | 50-150 |
| `long_run_test` | `long_run_sequence` | Coverage closure | 1000-5000 |

### 3.3 Corner Cases Covered

1. **Request withdrawal during stall** - Granted client deasserts req while grant_ready=0
2. **Non-granted client asserts during stall** - Other client asserts req during stall
3. **Simultaneous assert/withdraw** - One client withdraws, other asserts same cycle
4. **Reset during all states** - Idle, grant, stall
5. **Long stall with multiple req changes** - 20+ cycles with req toggling
6. **Rapid grant_ready toggle** - Backpressure on/off every cycle
7. **Extended idle** - 20+ cycles with no requests

---

## 4. Assertions (SVA)

### 4.1 Interface Assertions (in `rr_arbiter_if.sv`)

| ID | Property | Type | Description |
|----|----------|------|-------------|
| A1 | `p_one_hot_grant` | Safety | `grant_valid` → `$onehot(grant)` |
| A2 | `p_grant_implies_req_or_hold` | Safety | `grant_valid` → `grant != 0` |
| A3 | `p_ready_only_when_valid` | Warning | `grant_ready` → `grant_valid` |
| A4 | `p_grant_stable_until_ready` | Safety | Grant stable while `!grant_ready` |
| A5 | `p_rr_alternation_on_simul_req` | Safety | Fairness on simultaneous req |
| A6 | `p_no_spurious_grant` | Safety | No grant without req (except hold) |
| A7 | `p_eventual_grant` | Liveness | Req → grant within 100 cycles |
| A8 | `p_reset_clears_all` | Safety | Reset clears outputs |
| A9 | `p_no_x_on_grant/grant_valid` | Safety | No X on outputs |

### 4.2 Cover Properties (Reachability)

| ID | Property | Description |
|----|----------|-------------|
| C1 | `cover_single_req_0` | Client 0 single request granted |
| C2 | `cover_single_req_1` | Client 1 single request granted |
| C3 | `cover_simul_req_grant_0` | Simultaneous req → grant 0 |
| C4 | `cover_simul_req_grant_1` | Simultaneous req → grant 1 |
| C5 | `cover_ptr_transition_0_to_1` | RR pointer 0→1 (observable) |
| C6 | `cover_ptr_transition_1_to_0` | RR pointer 1→0 (observable) |
| C7 | `cover_grant_to_idle` | Grant → idle transition |
| C8 | `cover_reset_during_grant` | Reset during active grant |
| C9 | `cover_reset_during_stall` | Reset during stall |
| C10 | `cover_reset_during_idle` | Reset during idle |
| C11 | `cover_backpressure_1_cycle` | 1-cycle backpressure |
| C12 | `cover_backpressure_multi_cycle` | 2-5 cycle backpressure |
| C13 | `cover_withdrawal_during_hold` | Withdrawal during stall |
| C14 | `cover_new_req_during_hold` | New req from other client during stall |
| C15 | `cover_simul_assert_withdraw` | Simultaneous assert/withdraw |

---

## 5. Functional Coverage Plan

### 5.1 Covergroups (in `rr_arbiter_coverage.sv`)

| Covergroup | Coverpoints | Target |
|------------|-------------|--------|
| `cg_req_patterns` | req: 00, 01, 10, 11 | 100% |
| `cg_grant_patterns` | grant: 00, 01, 10 (11 illegal) | 100% |
| `cg_grant_valid` | grant_valid: 0, 1 | 100% |
| `cg_grant_ready` | grant_ready: 0, 1 | 100% |
| `cg_rr_ptr` | rr_ptr: 0, 1 (sampled on accept) | 100% |
| `cg_state_transitions` | state × next_state cross | 100% valid transitions |
| `cg_stall_duration` | stall_cycles: 0, 1, 2-5, 6-10, 11-20, >20 | 100% |
| `cg_req_during_stall` | req_change: none, withdraw, assert, both | 100% |
| `cg_reset_timing` | reset_during: idle, grant, stall | 100% |
| `cg_req_grant_cross` | req × grant_valid | 100% |
| `cg_rr_fairness_cross` | rr_ptr × simul_req × grant | 100% (fairness bins) |
| `cg_stall_req_cross` | stall × req_change | 100% |

### 5.2 Coverage Targets

| Metric | Target |
|--------|--------|
| Functional Coverage (all covergroups) | > 90% |
| Line Coverage | 100% |
| Branch/Condition Coverage | 100% |
| Toggle Coverage | 100% |
| FSM State Coverage | 100% |
| FSM Transition Coverage | 100% |
| Assertion Coverage | 100% (all covers hit) |

---

## 6. Code Coverage Targets

| Metric | Target | Rationale |
|--------|--------|-----------|
| **Line Coverage** | 100% | All executable lines must be hit |
| **Branch/Condition Coverage** | 100% | All FSM branches, case statements, if/else |
| **Toggle Coverage** | 100% | All signals (especially `rr_ptr`, `state`, outputs) |
| **FSM State Coverage** | 100% | All 3 states + transitions |
| **FSM Transition Coverage** | 100% | All 6 valid transitions |
| **Assertion Coverage** | 100% | All assertions attempted, covers hit |

---

## 7. Formal Verification Scope

### 7.1 Properties for Formal Proof

| Property | Type | Tool | Status |
|----------|------|------|--------|
| `grant_valid → $onehot(grant)` | Safety | Jasper/VC Formal | To prove |
| `grant_valid && !grant_ready → ##1 grant_valid` | Safety | Jasper/VC Formal | To prove |
| `grant_valid && grant_ready → ##1 (rr_ptr == $past(~rr_ptr))` | Safety | Jasper/VC Formal | To prove |
| `!rst_n → ##1 (state==IDLE && grant==0 && grant_valid==0 && rr_ptr==0)` | Safety | Jasper/VC Formal | To prove |
| `req != 0 → eventually grant_valid` | Liveness | Jasper/VC Formal | To prove (with fairness) |
| `rr_ptr only changes on grant_valid && grant_ready` | Safety | Jasper/VC Formal | To prove |

### 7.2 Formal Assumptions (Constraints)

| Assumption | Description |
|------------|-------------|
| `assume_grant_ready_eventually` | `grant_valid → eventually grant_ready` (fairness for liveness) |
| `assume_no_x_inputs` | `!$isunknown(req) && !$isunknown(grant_ready)` |
| `assume_reset_pulse_width` | `!rst_n` held for ≥ 2 cycles |

### 7.3 Formal Coverage

- All cover properties from Section 4.2 as formal cover statements
- State space exploration completeness check

---

## 8. Verification Environment Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    rr_arbiter_top (xsim)                        │
├─────────────────────────────────────────────────────────────────┤
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐  │
│  │   DUT        │  │  UVM Env     │  │   Assertions         │  │
│  │ rr_arbiter   │◄─►│  (active)    │  │  (in interface)      │  │
│  └──────────────┘  └──────┬───────┘  └──────────────────────┘  │
│                           │                                     │
│              ┌────────────┼────────────┐                         │
│              ▼            ▼            ▼                         │
│         ┌─────────┐ ┌──────────┐ ┌───────────┐                 │
│         │ Driver  │ │ Monitor  │ │ Scoreboard│                 │
│         └────┬────┘ └────┬─────┘ └─────┬─────┘                 │
│              │           │             │                        │
│              ▼           ▼             ▼                        │
│         ┌─────────────────────────────────────┐               │
│         │         Sequencer + Sequences       │               │
│         └─────────────────────────────────────┘               │
└─────────────────────────────────────────────────────────────────┘
```

---

## 9. Test Execution Strategy

### 9.1 Regression Modes

| Mode | Tests | Duration | Use Case |
|------|-------|----------|----------|
| **Smoke** | `single_client_0_test`, `single_client_1_test`, `reset_idle_test` | ~30 sec | Pre-commit |
| **Nightly** | All directed + corner + 3 random seeds | ~2 hr | Daily regression |
| **Full** | All tests + 20 random seeds + formal | ~8 hr | Pre-release |
| **Coverage** | Coverage-driven random until 100% functional coverage | Variable | Coverage closure |

### 9.2 Seed Management

- Fixed seeds for directed tests (reproducibility)
- Random seeds for randomized tests (diversity)
- Seed logged in test output for debug

---

## 10. Debug & Waveform Strategy

### 10.1 Signal Tracing (Per `waveform-debugging` skill)

| Signal Group | Signals | Dump Mode |
|--------------|---------|-----------|
| **Clock/Reset** | `clk`, `rst_n` | Always |
| **Interface** | `req`, `grant`, `grant_valid`, `grant_ready` | Always |
| **Internal State** | `state_reg`, `rr_ptr_reg`, `grant_reg`, `grant_valid_reg`, `req_reg` | Selective (on failure) |
| **FSM** | `state_reg`, `next_state` | Selective |
| **Coverage** | Covergroup sample points | On sample |

### 10.2 Waveform Output

- **Format**: VCD (for xsim) + WDB (Vivado native)
- **Naming**: `waves_<test_name>_<seed>.vcd/wdb`
- **Selective dumping**: Enabled via `UVM_VERBOSITY` and `+define+SELECTIVE_DUMP`

---

## 11. Risk Assessment & Mitigation

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| RR pointer not advancing correctly | Medium | High | SVA + directed fairness test + formal proof |
| Grant not held during backpressure | Low | High | SVA `grant_stable_until_ready` + extended stall test |
| Request lost during stall | Medium | High | Monitor captures req_reg, scoreboard checks |
| Reset doesn't clear all state | Low | High | Reset tests in all states + formal reset property |
| X-propagation on outputs | Low | Medium | SVA `$isunknown` checks + X-propagation sim |
| Coverage holes in corner cases | Medium | Medium | Corner case tests + cover properties |

---

## 12. Deliverables Checklist

- [x] Verification Plan (this document)
- [x] UVM Testbench Package (`rr_arbiter_pkg.sv`)
- [x] Interface with SVA (`rr_arbiter_if.sv`)
- [x] Sequence Item (`rr_arbiter_seq_item.sv`)
- [x] Sequencer (`rr_arbiter_sequencer.sv`)
- [x] Driver (`rr_arbiter_driver.sv`)
- [x] Monitor (`rr_arbiter_monitor.sv`)
- [x] Agent (`rr_arbiter_agent.sv`)
- [x] Scoreboard (`rr_arbiter_scoreboard.sv`)
- [x] Coverage Collector (`rr_arbiter_coverage.sv`)
- [x] Environment (`rr_arbiter_env.sv`)
- [x] Base Test (`rr_arbiter_base_test.sv`)
- [x] Directed Tests (`rr_arbiter_directed_test.sv` - 15 tests)
- [x] Random Tests (`rr_arbiter_random_test.sv` - 5 test classes)
- [x] Top-level Testbench (`rr_arbiter_top.sv`)
- [x] Vivado xsim TCL Script (`run_simulation.tcl`)
- [ ] Verification Reasoning Document (`verification_reasoning.md`)
- [ ] Simulation Results
- [ ] Coverage Reports
- [ ] Waveform Evidence
- [ ] Bug Analysis (if any)
- [ ] Final Verification Summary

---

## 13. Schedule & Milestones

| Milestone | Target Date | Criteria |
|-----------|-------------|----------|
| Testbench skeleton complete | Day 1 | All UVM components compile |
| Directed tests passing | Day 2 | All 15 directed tests pass |
| SVA assertions clean | Day 2 | Zero assertion failures |
| Random tests passing | Day 3 | 10 seeds pass |
| Functional coverage > 90% | Day 4 | All covergroups > 90% |
| Code coverage 100% | Day 4 | Line/branch/toggle/FSM 100% |
| Formal properties proven | Day 5 | All safety properties proven |
| Regression clean | Day 5 | Full regression passes |
| Sign-off | Day 5 | All deliverables complete |

---

*End of Verification Plan*