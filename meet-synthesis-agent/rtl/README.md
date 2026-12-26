# 💻 RTL Sources & Functional Testbench

## Files

- [interrupt_controller.sv](interrupt_controller.sv) — main synthesizable SystemVerilog RTL.
- [tb_interrupt_controller.sv](tb_interrupt_controller.sv) — self-checking Icarus testbench for the peripheral.
- [debug_tb.sv](debug_tb.sv) — focused debug testbench retained as experiment-development evidence.

## DUT Overview

The DUT aggregates eight level-sensitive interrupt inputs and provides enable, pending, clear and status registers through a lightweight register interface. See [architecture](../documentation/architecture.md) and [RTL explanation](../documentation/rtl_explanation.md).

## Compile and Simulate

From the project root:

```bash
iverilog -g2012 -o /tmp/interrupt_controller_sim rtl/interrupt_controller.sv rtl/tb_interrupt_controller.sv
vvp /tmp/interrupt_controller_sim
```

The committed run log is in [lint/iverilog/sim_final.log](../lint/iverilog/sim_final.log). Re-run locally to verify the current source; a stored log is evidence of a prior run, not a guarantee about future tool environments.
