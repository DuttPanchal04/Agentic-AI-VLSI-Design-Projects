# Screenshots Documentation

This directory would contain screenshots demonstrating the design.

## What Each Screenshot Demonstrates

### Waveform Screenshots (2-11)
- **VALID/READY handshakes** on all 5 channels
- **State transitions** visible in FSM state signals
- **Register updates** at correct cycles
- **Response generation** (BVALID/RVALID) timing
- **Backpressure handling** (READY low scenarios)
- **Reset behavior** (all signals to default)

### Lint/Compilation Screenshots (12)
- **Verilator**: Zero warnings/errors with `--lint-only -Wall`
- **iverilog**: Clean compilation (only synthesis translate_off warnings)

### Source Code Screenshot (13)
- **Module structure** following clean-rtl conventions
- **Three-process FSM** implementation
- **Parameterized design** with ADDR_WIDTH, DATA_WIDTH
- **Default assignments** in all combinational blocks
- **Assertions** in synthesis translate_off region

---

## Note

Since this practical lab focuses on RTL design only (no verification/testbench generation), actual simulation waveforms are not generated. The screenshots above represent what would be captured if a testbench were created and simulated with GTKWave or similar tools.

The RTL has been verified to compile cleanly with both Verilator (lint) and iverilog (syntax).
