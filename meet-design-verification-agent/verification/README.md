# 🧪 Verification Environment

This directory contains the Design Verification Agent's generated SystemVerilog/UVM source, verification plan, and simulation automation drafts for the 2-client round-robin arbiter.

> **Execution status:** UVM source and verification artifacts are present. A successful end-to-end simulator run has not yet been completed. Test results and measured coverage are therefore pending.

## 📁 Directory Structure

```text
verification/
├── README.md
├── uvm/
│   ├── rr_arbiter_pkg.sv
│   ├── rr_arbiter_if.sv
│   ├── rr_arbiter_seq_item.sv
│   ├── rr_arbiter_sequencer.sv
│   ├── rr_arbiter_driver.sv
│   ├── rr_arbiter_monitor.sv
│   ├── rr_arbiter_agent.sv
│   ├── rr_arbiter_scoreboard.sv
│   ├── rr_arbiter_coverage.sv
│   ├── rr_arbiter_env.sv
│   ├── rr_arbiter_base_test.sv
│   ├── rr_arbiter_directed_test.sv
│   ├── rr_arbiter_random_test.sv
│   └── rr_arbiter_top.sv
├── verification_plan/
│   └── verification_plan.md
└── scripts/
    └── run_simulation.tcl
```

The project also retains a top-level Tcl script at `../scripts/run_simulation.tcl`. The two scripts are historical automation drafts and should be compared before use; neither is currently documented as a validated simulation flow.

## 🏗️ UVM Source Architecture

| Source file | Intended responsibility |
|---|---|
| `rr_arbiter_pkg.sv` | Package and compile-time organization |
| `rr_arbiter_if.sv` | DUT/testbench interface, clocking blocks, SVA and cover properties |
| `rr_arbiter_seq_item.sv` | Transaction representation and constraints |
| `rr_arbiter_sequencer.sv` | Transaction arbitration between sequences and driver |
| `rr_arbiter_driver.sv` | Drives request and ready stimulus |
| `rr_arbiter_monitor.sv` | Observes interface activity and publishes transactions |
| `rr_arbiter_agent.sv` | Groups sequencer, driver, and monitor |
| `rr_arbiter_scoreboard.sv` | Reference-model-based expected/observed comparison |
| `rr_arbiter_coverage.sv` | Functional coverage collection |
| `rr_arbiter_env.sv` | Integrates agent, scoreboard, and coverage |
| `rr_arbiter_base_test.sv` | Common test setup and reusable behavior |
| `rr_arbiter_directed_test.sv` | Directed scenarios for specified behaviors |
| `rr_arbiter_random_test.sv` | Constrained-random scenarios |
| `rr_arbiter_top.sv` | Simulation top-level integration |

These descriptions explain the intended architecture. They do not imply that every component has been compiled or executed in the target simulator.

## 🧭 Verification Scope

The plan addresses the following areas:

1. Basic request/grant behavior for each client.
2. Simultaneous requests and round-robin priority rotation.
3. Grant acceptance and downstream backpressure.
4. Grant stability while a transfer is stalled.
5. Request assertion and withdrawal during a stall.
6. Reset from idle, active-grant, and stalled conditions.
7. Repeated arbitration, idle cycles, and rapid input changes.
8. Randomized request and ready patterns.
9. Safety checks, fairness-related properties, and reachability coverage.

See [verification_plan.md](verification_plan/verification_plan.md) for the requirement matrix and detailed scenario definitions.

## 🔎 Assertions and Coverage

The interface source contains SVA and cover-property code. The coverage source contains functional coverage definitions and cross-coverage intent.

Important distinction:

- **Written:** property and coverage source exists.
- **Compiled:** simulator accepted the source — not yet established for the complete environment.
- **Executed:** properties sampled during a simulation — pending.
- **Measured:** coverage database/report produced by a run — pending.
- **Proven:** formal engine discharged a property — pending.

Do not report assertion pass counts or coverage percentages until the corresponding tool output exists.

## 🧰 Simulator Integration Status

Vivado 2024.2/xsim and Verilator were both investigated. Configuration and compatibility problems prevented a completed run. UVM support varies by simulator and version, and successful parsing of SystemVerilog is not by itself proof that a UVM test can execute.

A sensible future bring-up sequence is:

1. Confirm the simulator executable and version.
2. Compile/elaborate the arbiter RTL alone.
3. Compile a minimal non-UVM SystemVerilog testbench.
4. Confirm clock/reset and basic stimulus.
5. Add assertions and check simulator support.
6. Integrate UVM libraries and compile the UVM package/components.
7. Run one directed test before attempting random regression.
8. Save logs, waveforms, seeds, and coverage databases.

The Tcl scripts in this repository are retained as drafts for investigation, not guaranteed one-command launchers.

## 📌 Result Reporting Rules

When a run is completed, record:

- Simulator name and exact version.
- Operating system and relevant environment setup.
- Compile and elaboration command.
- Test name and random seed.
- Exit code and final test summary.
- Assertion failures or pass summary.
- Functional and code coverage report paths.
- Waveform path and failure cycle, if applicable.

Until then, use **Pending** rather than PASS, 0 failures, or a guessed coverage percentage.

## 🔗 Related Documents

- [Project README](../README.md)
- [Design under verification](../design/README.md)
- [Verification plan](verification_plan/verification_plan.md)
- [DV agent reasoning](../agent_outputs/dv_agent/verification_reasoning.md)
- [Verification status](../results/verification_status.md)
