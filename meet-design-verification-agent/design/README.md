# 🧱 Arbiter RTL — Design Files

This directory contains the SystemVerilog implementation used as the design under verification (DUV) for the Design Verification Agent project.

## 📁 Contents

| Path | Description |
|---|---|
| `rtl/rr_arbiter.sv` | RTL implementation used by the verification environment |
| `original/rr_arbiter.sv` | Preserved original copy for reference |

The two files currently have the same content. Keep the original copy unchanged when making future experimental fixes so that design changes remain traceable.

## 🔌 Interface

The module is parameterized by `NUM_CLIENTS` and defaults to two clients.

| Signal | Direction | Description |
|---|---|---|
| `clk` | Input | Rising-edge clock |
| `rst_n` | Input | Active-low asynchronous reset |
| `req_i[NUM_CLIENTS-1:0]` | Input | Request vector |
| `grant_ready_i` | Input | Downstream ready/acceptance signal |
| `grant_valid_o` | Output | Indicates a valid grant |
| `grant_o[NUM_CLIENTS-1:0]` | Output | One-hot grant vector when valid |

Refer to the [behavioral specification](../docs/problem_statement/design_specification.md) for the intended externally observable behavior. The [architecture notes](../docs/architecture/architecture_notes.md) describe the current implementation.

## 🔍 Review Guidance

When reviewing the RTL, pay particular attention to:

- Reset assertion and release behavior.
- One-hot grant behavior.
- Priority selection when both requests are active.
- Whether priority advances only after an accepted transfer.
- Grant stability during backpressure.
- Request changes while a grant is stalled.
- Behavior when a request is withdrawn.
- State recovery and idle behavior.

## ⚠️ Validation Status

The RTL source is available for inspection and is the input to the DV work. The end-to-end simulation has not completed successfully in the current environment. This README therefore does not label the implementation simulation-passed or claim that the assertions have executed.

A future validated run should record the exact tool version, compile/elaboration command, test selection, seed, log, and waveform where applicable.

## 🔗 Related Files

- [Design specification](../docs/problem_statement/design_specification.md)
- [Architecture notes](../docs/architecture/architecture_notes.md)
- [Verification plan](../verification/verification_plan/verification_plan.md)
- [UVM testbench](../verification/uvm/)
- [Project overview](../README.md)
