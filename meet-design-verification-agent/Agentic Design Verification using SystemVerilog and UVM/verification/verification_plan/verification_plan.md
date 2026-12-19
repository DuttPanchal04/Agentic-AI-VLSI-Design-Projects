# Verification Plan: 2-Client Round-Robin Request Arbiter with Backpressure Support

## 1. Overview

This document defines the verification strategy for the `rr_arbiter` module — a 2-client round-robin arbiter with backpressure support via `grant_valid`/`grant_ready` handshake.

**DUT**: `rr_arbiter.sv` (SystemVerilog, parameterized for 2 clients)
**Verification Methodology**: UVM 1.2 + SVA (SystemVerilog Assertions) + Formal + Coverage-driven
**Target Simulator**: Vivado xsim

---

## 2. Requirement Traceability Matrix

| Req ID | Specification Requirement | Verification Method | Test Scenarios | Coverage Points |
|--------|---------------------------|---------------------|----------------|-----------------|
| **REQ-01** | Basic arbitration: single request → immediate grant | Directed + Random | `single_req_test`, `random_test` | `cp_single_req`, `cp_grant_valid` |
| **REQ-02** | One-hot grant when `grant_valid=1` | SVA + Directed | `one_hot_grant_test`, `sva_one_hot` | `cp_one_hot` |
| **REQ-03** | Round-robin on simultaneous requests (both req=1) | Directed + Random + Cover | `simul_req_test`, `rr_fairness_test` | `cp_rr_alternation`, `cp_rr_ptr_transition` |
| **REQ-04** | RR pointer advances only on accepted transaction (`grant_valid && grant_ready`) | SVA + Directed | `backpressure_test`, `rr_ptr_advance_test` | `cp_rr_ptr_advance`, `cp_accepted_xact` |
| **REQ-05** | Backpressure: grant held when `grant_ready=0` | Directed + Random + SVA | `backpressure_test`, `extended_stall_test` | `cp_grant_hold`, `cp_stall_cycles` |
| **REQ-06** | Request registration during stall | Directed + Random | `req_during_stall_test`, `req_change_stall_test` | `cp_req_capture_stall` |
| **REQ-07** | Request withdrawal during stall: held grant completes | Directed + Corner | `req_withdrawal_stall_test` | `cp_withdrawal_during_hold` |
| **REQ-08** | Simultaneous assertion/withdrawal handled deterministically | Corner + Random | `simul_assert_withdraw_test` | `cp_simul_change` |
| **REQ-09** | Reset behavior: outputs cleared, pointer=0 | Directed + SVA | `reset_test`, `reset_during_grant_test`, `reset_during_stall_test` | `cp_reset_recovery` |
| **REQ-10** | Idle behavior: `grant_valid=0`, `grant=00`, pointer retains value | Directed | `idle_test`, `ptr_retention_test` | `cp_idle`, `cp_ptr_retention` |
| **REQ-11** | Initial priority: client 0 after reset | Directed | `initial_priority_test` | `cp_initial_priority` |
| **REQ-12** | No grant without request (except hold) | SVA + Directed | `no_grant_without_req_test` | `cp_no_spurious_grant` |
| **REQ-13** | X-propagation check on outputs | SVA | `sva_x_check` | N/A (assertion) |

---

## 3. Test Scenarios

### 3.1 Directed Tests (Regression Suite)

| Test Name | Description | Stimulus Pattern | Checks |
|-----------|-------------|------------------|--------|
| `single_client_0_test` | Only client 0 requests, immediate ready | `req=2'b01`, `grant_ready=1` after 1 cycle | Grant to client 0, `grant_valid=1`, RR ptr advances |
| `single_client_1_test` | Only client 1 requests, immediate ready | `req=2'b10`, `grant_ready=1` after 1 cycle | Grant to client 1, `grant_valid=1`, RR ptr advances |
| `simultaneous_req_ptr0_test` | Both request, ptr=0 (initial) | `req=2'b11`, `grant_ready=1` | Grant to client 0, ptr→1 |
| `simultaneous_req_ptr1_test` | Both request, ptr=1 | Pre-load ptr=1, `req=2'b11`, `grant_ready=1` | Grant to client 1, ptr→0 |
| `backpressure_hold_test` | Grant issued, `grant_ready=0` for N cycles | `req=2'b01`, `grant_ready=0` for 5 cycles, then 1 | Grant held for 5 cycles, no ptr advance until ready |
| `backpressure_req_capture_test` | New request during stall captured | `req=2'b01` → grant held → `req=2'b11` during stall → ready | Client 1 request registered, next grant to client 1 |
| `req_withdrawal_during_stall_test` | Granted client withdraws during stall | `req=2'b01` → grant held → `req=2'b00` during stall → ready | Grant to client 0 completes despite withdrawal |
| `req_assertion_during_stall_test` | Non-granted client asserts during stall | `req=2'b01` → grant held → `req=2'b11` during stall → ready | Client 1 request registered for next arbitration |
| `simultaneous_assert_withdraw_test` | Both clients change req in same cycle during stall | `req=2'b01` → grant held → `req=2'b10` same cycle → ready | Deterministic behavior, no glitch |
| `reset_idle_test` | Reset during idle | Assert `rst_n=0` for 3 cycles | All outputs 0, ptr=0, state=IDLE |
| `reset_during_grant_test` | Reset during active grant | Issue grant → assert `rst_n=0` before ready | All outputs 0, ptr=0, state=IDLE |
| `reset_during_stall_test` | Reset during backpressure stall | Grant held, `grant_ready=0` → assert `rst_n=0` | All outputs 0, ptr=0, state=IDLE |
| `idle_no_req_test` | No requests, verify idle behavior | `req=2'b00` for 20 cycles | `grant_valid=0`, `grant=00`, ptr retains value |
| `ptr_retention_idle_test` | Verify ptr retains value across idle | Grant accepted (ptr→1) → idle 10 cycles → new req | ptr=1 when new simultaneous request arrives |
| `initial_priority_test` | After reset, client 0 has priority | Reset → simultaneous req | Grant to client 0 |

### 3.2 Corner Case Tests

| Test Name | Description | Why Corner Case |
|-----------|-------------|-----------------|
| `req_glitch_during_grant_test` | Request toggles rapidly during grant hold | Metastability/glitch handling |
| `grant_ready_glitch_test` | `grant_ready` pulses for 1 cycle then deasserts | Handshake edge cases |
| `reset_pulse_test` | Short reset pulse (1 cycle) during operation | Reset recovery timing |
| `max_stall_test` | Extended stall (100 cycles) with varying requests | Request buffer overflow check (should not overflow — single register) |
| `alternating_req_test` | Clients alternate requests every cycle | Stress arbitration logic |

### 3.3 Randomized Tests (Coverage-Driven)

| Test Name | Description | Constraints | Coverage Goals |
|-----------|-------------|-------------|----------------|
| `random_basic_test` | Random `req` and `grant_ready` for 10K cycles | `req` any 2-bit, `grant_ready` 0/1 weighted 70/30 | All coverage bins hit |
| `random_heavy_stall_test` | Random with high stall probability | `grant_ready` 0 weighted 90% | Deep stall coverage |
| `random_fairness_test` | Continuous simultaneous requests, random ready | `req=2'b11` always, `grant_ready` random | RR alternation coverage |
| `random_burst_test` | Burst requests with gaps | `req` burst of 5-20 cycles, idle 1-10 cycles | Burst handling, ptr retention |
| `random_reset_test` | Random stimulus with periodic resets | Reset every 500-2000 cycles | Reset recovery coverage |

---

## 4. Assertion Coverage Plan (SVA)

### 4.1 Immediate Assertions (Protocol Checks)

| Assertion | Description | Severity | Coverage |
|-----------|-------------|----------|----------|
| `assert_one_hot_grant` | `grant_valid → $onehot(grant)` | Error | `cov_one_hot` |
| `assert_grant_valid_implies_req` | `grant_valid → (grant != 0)` | Error | `cov_grant_implies_req` |
| `assert_no_grant_without_req_except_hold` | `!grant_valid && !hold → grant == 0` | Error | `cov_no_spurious` |
| `assert_ready_only_when_valid` | `grant_ready → grant_valid` | Warning | `cov_ready_valid` |
| `assert_rr_ptr_toggles_on_accept` | `grant_valid && grant_ready → rr_ptr toggles` | Error | `cov_rr_ptr_toggle` |
| `assert_no_x_on_outputs` | `!$isunknown(grant) && !$isunknown(grant_valid)` | Error | N/A |
| `assert_legal_state` | `state in {IDLE, GRANT_0, GRANT_1}` | Error | `cov_state` |

### 4.2 Concurrent Assertions (Temporal Properties)

| Assertion | Description | Type | Coverage |
|-----------|-------------|------|----------|
| `assert_grant_stable_until_ready` | `grant_valid && !grant_ready → ##1 grant_valid && grant stable` | Safety | `cov_grant_hold` |
| `assert_eventual_grant` | `req != 0 → eventually grant_valid` | Liveness | `cov_eventual_grant` |
| `assert_rr_fairness` | `req==3 && grant_valid && grant_ready → next grant alternates` | Fairness | `cov_rr_fairness` |
| `assert_ptr_advance_only_on_accept` | `rr_ptr changes → grant_valid && grant_ready` | Safety | `cov_ptr_advance_cond` |
| `assert_reset_clears_all` | `!rst_n → ##1 (grant==0 && grant_valid==0 && state==IDLE && ptr==0)` | Safety | `cov_reset` |

### 4.3 Cover Properties (Reachability)

| Cover Property | Description | Target |
|----------------|-------------|--------|
| `cover_single_req_0` | Client 0 request granted | 100+ hits |
| `cover_single_req_1` | Client 1 request granted | 100+ hits |
| `cover_simul_req_grant_0` | Simultaneous req, grant to client 0 | 50+ hits |
| `cover_simul_req_grant_1` | Simultaneous req, grant to client 1 | 50+ hits |
| `cover_backpressure_1_cycle` | 1-cycle stall | 20+ hits |
| `cover_backpressure_multi_cycle` | Multi-cycle stall (2-10 cycles) | 20+ hits |
| `cover_backpressure_long` | Long stall (>10 cycles) | 10+ hits |
| `cover_req_withdrawal_during_hold` | Withdrawal during stall | 10+ hits |
| `cover_req_assertion_during_hold` | New request during stall | 10+ hits |
| `cover_reset_during_idle` | Reset in IDLE | 5+ hits |
| `cover_reset_during_grant` | Reset during active grant | 5+ hits |
| `cover_reset_during_stall` | Reset during stall | 5+ hits |
| `cover_ptr_transition_0_to_1` | RR ptr 0→1 | 50+ hits |
| `cover_ptr_transition_1_to_0` | RR ptr 1→0 | 50+ hits |
| `cover_idle_to_grant_0` | IDLE → GRANT_0 transition | 50+ hits |
| `cover_idle_to_grant_1` | IDLE → GRANT_1 transition | 50+ hits |
| `cover_grant_to_idle` | GRANT_0/1 → IDLE transition | 100+ hits |

---

## 5. Functional Coverage Plan

### 5.1 Covergroups

| Covergroup | Coverpoints | Crosses | Target |
|------------|-------------|---------|--------|
| `cg_req_patterns` | `req[1:0]` (4 values) | — | 100% bins |
| `cg_grant_patterns` | `grant[1:0]` (3 values: 00, 01, 10) | — | 100% bins |
| `cg_grant_valid` | `grant_valid` (0, 1) | — | 100% bins |
| `cg_grant_ready` | `grant_ready` (0, 1) | — | 100% bins |
| `cg_rr_ptr` | `rr_ptr` (0, 1) | — | 100% bins |
| `cg_state_transitions` | `state` (IDLE, GRANT_0, GRANT_1) | `state → next_state` | 100% transitions |
| `cg_stall_duration` | `stall_cycles` (0, 1, 2-5, 6-10, 11-20, >20) | — | All bins hit |
| `cg_req_during_stall` | `req_change_during_stall` (none, withdraw_granted, assert_ungranted, both) | — | All bins hit |
| `cg_reset_timing` | `reset_during` (idle, grant, stall) | — | All bins hit |

### 5.2 Key Cross Coverage

| Cross | Description | Target |
|-------|-------------|--------|
| `req × grant_valid` | All request patterns with grant valid/deasserted | 100% |
| `rr_ptr × simultaneous_req × grant` | Fairness: ptr value vs grant decision when both request | 100% |
| `stall_duration × req_change` | Stall length vs request changes during stall | 100% |
| `state × grant_ready` | State vs ready signal | 100% |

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
| `req != 0 → eventually grant_valid` | Liveness | Jasper/VC Formal | To prove (with fairness on grant_ready) |
| `rr_ptr only changes on grant_valid && grant_ready` | Safety | Jasper/VC Formal | To prove |

### 7.2 Formal Assumptions (Constraints)

| Assumption | Description |
|------------|-------------|
| `assume_grant_ready_eventually` | `grant_valid → eventually grant_ready` (fairness for liveness) |
| `assume_no_x_inputs` | `!$isunknown(req) && !$isunknown(grant_ready)` |
| `assume_reset_pulse_width` | `!rst_n` held for ≥ 2 cycles |

### 7.3 Formal Coverage

- All cover properties from Section 4.3 as formal cover statements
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

- **Format**: VCD (for xsim) + FSDB (if Verdi available)
- **Naming**: `waves_<test_name>_<seed>.vcd`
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

- [ ] Verification Plan (this document)
- [ ] UVM Testbench Package (`rr_arbiter_pkg.sv`)
- [ ] Interface with SVA (`rr_arbiter_if.sv`)
- [ ] Sequence Item (`rr_arbiter_seq_item.sv`)
- [ ] Sequencer (`rr_arbiter_sequencer.sv`)
- [ ] Driver (`rr_arbiter_driver.sv`)
- [ ] Monitor (`rr_arbiter_monitor.sv`)
- [ ] Agent (`rr_arbiter_agent.sv`)
- [ ] Scoreboard (`rr_arbiter_scoreboard.sv`)
- [ ] Coverage Collector (`rr_arbiter_coverage.sv`)
- [ ] Environment (`rr_arbiter_env.sv`)
- [ ] Base Test (`rr_arbiter_base_test.sv`)
- [ ] Directed Tests (`rr_arbiter_directed_test.sv`)
- [ ] Random Tests (`rr_arbiter_random_test.sv`)
- [ ] Top-level Testbench (`rr_arbiter_top.sv`)
- [ ] Vivado xsim TCL Script (`run_simulation.tcl`)
- [ ] Verification Reasoning Document (`verification_reasoning.md`)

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