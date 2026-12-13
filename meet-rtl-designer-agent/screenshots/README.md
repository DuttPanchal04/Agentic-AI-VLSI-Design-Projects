# Screenshots Documentation

This directory would contain screenshots demonstrating the design. Since this is a text-based RTL design task without GUI tools, the following screenshots are described for reference:

## Screenshots to Capture (if using GUI tools)

| # | Screenshot | Description |
|---|------------|-------------|
| 1 | `block_diagram.png` | High-level block diagram showing AXI4-Lite channels, Write FSM, Register File, Read FSM |
| 2 | `write_fsm_waveform.png` | GTKWave waveform showing write transaction: AW → W → B response with all handshakes |
| 3 | `read_fsm_waveform.png` | GTKWave waveform showing read transaction: AR → R data with handshakes |
| 4 | `simultaneous_aw_w.png` | Waveform showing AW and W arriving in same cycle |
| 5 | `write_aw_first.png` | Waveform showing AW arriving before W (WR_ADDR_ACCEPTED state) |
| 6 | `write_w_first.png` | Waveform showing W arriving before AW (WR_DATA_ACCEPTED state) |
| 7 | `byte_write_wstrb.png` | Waveform demonstrating byte-level write with WSTRB (e.g., 0b0011) |
| 8 | `read_ctrl_reg.png` | Waveform showing read from CTRL_REG (0x00) returning written value |
| 9 | `read_status_reg.png` | Waveform showing read from STATUS_REG (0x04) returning 0xDEADBEEF |
| 10 | `read_unsupported.png` | Waveform showing read from unsupported address returning 0 |
| 11 | `reset_waveform.png` | Waveform showing asynchronous reset behavior (rst_n assertion) |
| 12 | `verilator_lint.png` | Terminal showing clean Verilator lint output |
| 13 | `rtl_file_view.png` | Editor view of the complete axi4_lite_slave.sv |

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