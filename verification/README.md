# UVM Verification Directory

## Overview
Complete **UVM 1.2 testbench** for the RR Arbiter with **SVA assertions**, **functional coverage**, and **20 test classes** (15 directed + 5 randomized).

## Directory Structure

```
verification/
└── uvm/
    ├── rr_arbiter_pkg.sv           ← Package (includes all components in order)
    ├── rr_arbiter_if.sv            ← Interface + 26 SVA assertions + 16 cover properties
    ├── rr_arbiter_seq_item.sv      ← Transaction class with weighted constraints
    ├── rr_arbiter_sequencer.sv     ← UVM sequencer
    ├── rr_arbiter_driver.sv        ← Driver (backpressure, reset, stall support)
    ├── rr_arbiter_monitor.sv       ← Monitor (dual analysis ports)
    ├── rr_arbiter_agent.sv         ← Agent (driver+monitor+sequencer, active/passive)
    ├── rr_arbiter_scoreboard.sv    ← Scoreboard (dual TLM FIFO + reference model)
    ├── rr_arbiter_coverage.sv      ← 11 covergroups for functional coverage
    ├── rr_arbiter_env.sv           ← Environment (agent+scoreboard+coverage)
    ├── rr_arbiter_base_test.sv     ← Base test (reset, topology, common sequence)
    ├── rr_arbiter_directed_test.sv ← 15 directed test classes
    ├── rr_arbiter_random_test.sv   ← 5 randomized test classes
    └── rr_arbiter_top.sv           ← Top-level testbench (xsim compatible)
```

---

## Component Details

### 1. Interface (`rr_arbiter_if.sv`)
**Modports:**
- `dut_port` — DUT connection (input clk/rst_n/req/grant_ready, output grant/grant_valid)
- `drv_port` — Driver clocking block (drives req/grant_ready, samples grant/grant_valid)
- `mon_port` — Monitor clocking block (samples all signals)

**SVA Assertions (26):**
| ID | Property | Type | Description |
|----|----------|------|-------------|
| A1 | `p_one_hot_grant` | Safety | `grant_valid → $onehot(grant)` |
| A2 | `p_grant_implies_req_or_hold` | Safety | `grant_valid → grant != 0` |
| A3 | `p_ready_only_when_valid` | Warning | `grant_ready → grant_valid` |
| A4 | `p_grant_stable_until_ready` | Safety | Grant stable while `!grant_ready` |
| A5 | `p_rr_alternation_on_simul_req` | Safety | Fairness on simultaneous requests |
| A6 | `p_no_spurious_grant` | Safety | No grant without req (except hold) |
| A7 | `p_eventual_grant` | Liveness | `req != 0 → ##[1:100] grant_valid` |
| A8 | `p_reset_clears_all` | Safety | Reset clears outputs |
| A9 | `p_no_x_on_grant` | Safety | No X on grant |
| A10 | `p_no_x_on_grant_valid` | Safety | No X on grant_valid |

**Cover Properties (16):**
- Single/simultaneous request grants (C1-C4)
- RR pointer transitions (C5-C6)
- Grant→idle (C7)
- Reset during grant/stall/idle (C8-C10)
- Backpressure 1-cycle & multi-cycle (C11-C12)
- Withdrawal/new req during hold (C13-C14)
- Simultaneous assert/withdraw (C15)

---

### 2. Sequence Item (`rr_arbiter_seq_item.sv`)
```systemverilog
rand logic [1:0]      req;           // Request from two clients
rand logic            grant_ready;   // Downstream ready (backpressure)
logic                 grant_valid;   // Grant valid from DUT
logic [1:0]           grant;         // Grant selection from DUT
rand int              stall_cycles;  // Cycles to hold grant_ready=0
rand bit              is_reset;      // Reset transaction flag
```

**Constraints:**
| Field | Distribution |
|-------|--------------|
| `req` | 10% idle (00), 30% client 0 (01), 30% client 1 (10), 30% both (11) |
| `grant_ready` | 70% ready (1), 30% backpressure (0) |
| `stall_cycles` | 50% 0, 30% 1-3, 15% 4-10, 5% 11-20 |
| `is_reset` | 1% reset, 99% normal |

---

### 3. Driver (`rr_arbiter_driver.sv`)
- Drives `req` and `grant_ready` via `drv_cb` clocking block
- Handles `stall_cycles`: holds `grant_ready=0` for specified cycles
- `drive_reset()`: Drives reset for 3-10 random cycles

---

### 4. Monitor (`rr_arbiter_monitor.sv`)
- Samples all signals via `mon_cb` every posedge
- **Dual analysis ports:**
  - `ap_item` → Input transactions (for coverage)
  - `ap_output` → Output transactions (for scoreboard)
- Tracks grant phase for coverage/debug

---

### 5. Scoreboard (`rr_arbiter_scoreboard.sv`)
**Dual TLM FIFO Architecture:**
- `input_fifo` — Receives monitor `ap_item` (input transactions)
- `output_fifo` — Receives monitor `ap_output` (actual DUT outputs)

**Reference Model:**
- Mirrors DUT FSM exactly: `REF_IDLE`, `REF_GRANT_0`, `REF_GRANT_1`
- Tracks `rr_ptr`, `req_reg`, `ref_grant`, `ref_grant_valid`
- Handles reset, backpressure hold, grant completion identically to DUT

**Statistics Tracked:**
- `total_transactions`, `passed_transactions`, `failed_transactions`
- `grant_hold_cycles`, `rr_ptr_advances`

---

### 6. Coverage (`rr_arbiter_coverage.sv`)
**11 Covergroups:**

| Covergroup | Coverpoints | Key Cross |
|------------|-------------|-----------|
| `cg_req_patterns` | req: 00,01,10,11 | — |
| `cg_grant_patterns` | grant: 00,01,10 (11 illegal) | — |
| `cg_grant_valid` | grant_valid: 0,1 | — |
| `cg_grant_ready` | grant_ready: 0,1 | — |
| `cg_rr_ptr` | rr_ptr: 0,1 (on accept) | — |
| `cg_state_transitions` | state × next_state | 6 valid transitions |
| `cg_stall_duration` | stall_cycles: 0,1,2-5,6-10,11-20,>20 | — |
| `cg_req_during_stall` | req_change: none,withdraw,assert,both | — |
| `cg_reset_timing` | reset_during: idle,grant,stall | — |
| `cg_req_grant_cross` | req × grant_valid | — |
| `cg_rr_fairness_cross` | rr_ptr × simul_req × grant | **Fairness proof** |
| `cg_stall_req_cross` | stall × req_change | — |

**Coverage Targets:**
- Functional coverage: > 90% (all covergroups)
- Code coverage: 100% (line, branch, toggle, FSM)
- Assertion coverage: 100% (all cover properties hit)

---

### 7. Environment (`rr_arbiter_env.sv`)
```systemverilog
agent       ← rr_arbiter_agent (active)
scoreboard  ← rr_arbiter_scoreboard
coverage    ← rr_arbiter_coverage (optional, enable_coverage=1)
```
**Connections:**
- `agent.monitor.ap_item` → `scoreboard.input_fifo`
- `agent.monitor.ap_output` → `scoreboard.output_fifo`
- `agent.monitor.ap_item` → `coverage.analysis_export` (if enabled)

---

### 8. Tests

#### Directed Tests (15 classes in `rr_arbiter_directed_test.sv`)
| Test Class | Target Scenario |
|------------|-----------------|
| `rr_arbiter_single_client_0_test` | Client 0 only, immediate grant |
| `rr_arbiter_single_client_1_test` | Client 1 only, immediate grant |
| `rr_arbiter_simultaneous_req_test` | 10× simultaneous req, verify alternation |
| `rr_arbiter_backpressure_test` | Multi-cycle stall, req during stall |
| `rr_arbiter_reset_idle_test` | Reset in idle state |
| `rr_arbiter_reset_grant_test` | Reset during active grant |
| `rr_arbiter_reset_stall_test` | Reset during backpressure stall |
| `rr_arbiter_withdrawal_during_stall_test` | Granted client withdraws req |
| `rr_arbiter_assert_ungranted_during_stall_test` | Non-granted client asserts |
| `rr_arbiter_simul_assert_withdraw_test` | One withdraws, other asserts |
| `rr_arbiter_repeated_cycles_test` | 5× complete arbitration cycles |
| `rr_arbiter_long_backpressure_test` | 20-cycle stall with req changes |
| `rr_arbiter_rapid_changes_test` | 20 random single requests |
| `rr_arbiter_grant_ready_toggle_test` | 5× rapid grant_ready toggle |
| `rr_arbiter_idle_test` | 20-cycle idle periods |

#### Randomized Tests (5 classes in `rr_arbiter_random_test.sv`)
| Test Class | Sequence | Focus | Transactions |
|------------|----------|-------|--------------|
| `rr_arbiter_random_test` | `random_sequence` | General functionality | 50-1000 |
| `rr_arbiter_stress_test` | `stress_sequence` | Heavy backpressure (60%) | 100-1000 |
| `rr_arbiter_fairness_test` | `fairness_sequence` | Simultaneous req (70%) | 50-100 |
| `rr_arbiter_reset_heavy_test` | `reset_heavy_sequence` | Frequent resets (10%) | 50-150 |
| `rr_arbiter_long_run_test` | `long_run_sequence` | Coverage closure | 1000-5000 |

---

### 9. Top-Level Testbench (`rr_arbiter_top.sv`)
- **Clock**: 100 MHz (10 ns period)
- **Reset**: 3 cycles active-low
- **UVM Config**: Sets virtual interfaces in `uvm_config_db`
- **Waveform**: `$dumpfile("waves.vcd")`, `$dumpvars(0, rr_arbiter_top)`
- **Timeout**: 1ms watchdog

---

## Running Simulations

### Using the Automation Script
```bash
cd meet_design_verification_agent
vivado -mode batch -source scripts/run_simulation.tcl -tclargs -test <TEST_NAME> -seed <SEED>
```

### Script Options
| Option | Description |
|--------|-------------|
| `-test <name>` | UVM test name (default: `rr_arbiter_random_test`) |
| `-seed <int>` | Random seed (default: 1) |
| `-compile_only` | Compile/elaborate only, no simulation |
| `-gui` | Launch Vivado GUI for waveform debug |
| `-no_coverage` | Disable coverage compilation |

### Example Commands
```bash
# Smoke test
vivado -mode batch -source scripts/run_simulation.tcl -tclargs -test rr_arbiter_single_client_0_test -seed 1

# Random test with specific seed
vivado -mode batch -source scripts/run_simulation.tcl -tclargs -test rr_arbiter_random_test -seed 42

# Fairness test (coverage-focused)
vivado -mode batch -source scripts/run_simulation.tcl -tclargs -test rr_arbiter_fairness_test -seed 123

# Long run for coverage closure
vivado -mode batch -source scripts/run_simulation.tcl -tclargs -test rr_arbiter_long_run_test -seed 789

# GUI debug
vivado -mode gui -source scripts/run_simulation.tcl -tclargs -test rr_arbiter_backpressure_test -seed 1 -gui
```

---

## Results Location
After simulation, results are copied to:
```
results/
├── logs/simulate_<test>_<seed>.log
├── waveforms/waves_<test>_<seed>.wdb (Vivado native)
├── waveforms/waves_<test>_<seed>.vcd (VCD)
└── coverage/coverage_<test>_<seed>.ccdb + coverage_report_<test>_<seed>.html
```

---

## Debug & Waveform Strategy

### Signal Groups (per `waveform-debugging` skill)
| Group | Signals | Dump Mode |
|-------|---------|-----------|
| **Always** | `clk`, `rst_n`, `req`, `grant`, `grant_valid`, `grant_ready` | Always |
| **On Failure** | `state_reg`, `rr_ptr_reg`, `grant_reg`, `grant_valid_reg`, `req_reg` | Selective |
| **Coverage** | Covergroup sample points | Via UVM info |

### Debug Methods
1. **Binary Search**: Run failing test → enable selective DUT dump → find divergence cycle
2. **Reverse Trace**: Start at assertion failure → trace grant → FSM → next-state → registered inputs
3. **Good vs Bad**: Compare passing vs failing waveform at divergence point

---

## Related Documentation
- [Verification Plan](../docs/verification_plan/verification_plan.md) — Complete test matrix, SVA, coverage
- [DV Agent Reasoning](../agent_outputs/dv_agent/verification_reasoning.md) — Verification strategy, risk analysis
- [Agent Workflow](../docs/workflow/agent_workflow.md) — How RTL→DV agents collaborated