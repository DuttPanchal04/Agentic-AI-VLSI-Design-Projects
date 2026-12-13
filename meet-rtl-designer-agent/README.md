# 🤖 Meet the RTL Design Engineer Agent

### AXI4-Lite Slave Peripheral | SystemVerilog

A hands-on exploration of an AI-assisted RTL design workflow. This project implements a **32-bit AXI4-Lite slave peripheral** with two memory-mapped registers.

---

## 📌 Project Overview

This project implements a **32-bit AXI4-Lite slave peripheral** with two memory-mapped registers, designed as a practical exercise for RTL design engineers. The implementation follows SystemVerilog best practices, three-process FSM methodology, and AXI4-Lite protocol specifications with **100% compliance to all four VLSI Agent Kit skills**: `systemverilog-coding`, `fsm-design`, `axi-protocols`, and `clean-rtl`.

## 🎯 Problem Statement

Design an AXI4-Lite slave peripheral containing:

- **CTRL_REG** at address `0x00` — Read/Write, 32-bit control register.
- **STATUS_REG** at address `0x04` — Read-only, returns constant `0xDEAD_BEEF`.

The peripheral must implement all five AXI4-Lite channels with proper VALID/READY handshakes, support independent write address/data acceptance, byte-level writes via WSTRB, proper error responses (SLVERR/DECERR), and asynchronous active-low reset.

## ✨ Features

| Feature | Implementation |
|---|---|
| AXI4-Lite Compliance | All 5 channels (AW, W, B, AR, R) |
| Register Map | 2 registers (0x00 R/W, 0x04 R) |
| Data Width | 32-bit |
| Address Width | 32-bit |
| Write Support | Byte-level via WSTRB[3:0] |
| Read Support | Combinational (1-cycle latency) |
| Outstanding Transactions | 1 write, 1 read |
| Reset | Active-low asynchronous (rst_n) |
| Response Codes | OKAY, SLVERR, DECERR |
| FSM Encoding | One-hot (FPGA optimized) |
| FSM Style | Three-process (seq + comb NS + comb out) |
| Error Recovery | ERROR states in both FSMs |

## 🗂️ Folder Structure

```text
meet-rtl-designer-agent/
│
├── README.md                          # Project overview
│
├── problem-statement/
│   └── axi4_lite_specification.md    # Complete specification
│
├── prompts/
│   └── rtl_design_prompt.md          # RTL design prompt
│
├── architecture/
│   ├── block_diagram.txt             # High-level block diagram
│   ├── write_fsm.txt                 # Write FSM state diagram (one-hot)
│   ├── read_fsm.txt                  # Read FSM state diagram (one-hot)
│   └── architecture_notes.md         # Detailed architecture notes
│
├── rtl/
│   └── axi4_lite_slave.sv            # SystemVerilog RTL (100% skill compliant)
│
├── review/
│   └── rtl_review_report.md          # RTL review findings (100% compliant)
│
├── screenshots/
│   └── README.md                     # Screenshot documentation
│
└── results/
    └── execution_summary.md          # Execution summary
```

## ⚙️ Design Assumptions

1. **Educational IP**: Not production-ready; simplified for learning.
2. **Single Outstanding Transaction**: One write and one read at a time.
3. **Independent Channels**: Read and write operate independently.
4. **Single Clock Domain**: All logic synchronous to `clk`.
5. **No External Memory**: Registers implemented as flip-flops.
6. **STATUS_REG Constant**: Returns `0xDEAD_BEEF` (demonstration value).
7. **Unsupported Addresses**:
   - Reads return `0x00000000` with DECERR.
   - Writes ignored with DECERR response.
8. **STATUS_REG Writes**: Ignored with SLVERR response.
9. **No Exclusive Access**: EXOKAY not supported.
10. **Parameter Validation**: ADDR_WIDTH=32, DATA_WIDTH=32 enforced at elaboration.

## 🗺️ Register Map

| Register | Address | Access | Reset Value | Description |
|---|---|---|---|---|
| CTRL_REG | 0x0000_0000 | R/W | 0x0000_0000 | 32-bit control register, byte-writable via WSTRB |
| STATUS_REG | 0x0000_0004 | R | 0xDEAD_BEEF | Read-only status register (constant) |

## 🏗️ Architecture Overview

### High-Level Block Diagram

```text
┌─────────────────────────────────────────────────────────────────────────────┐
│                          AXI4-Lite Slave Peripheral                         │
│                                                                              │
│  Write Channels          Register File          Read Channels               │
│  ┌─────────┐             ┌──────────┐            ┌─────────┐                 │
│  │ AW Chan │────────────▶│ CTRL_REG │◀───────────▶│ AR Chan │                 │
│  │ W Chan  │  (WSTRB)    │(0x00,R/W)│            │ R Chan  │                 │
│  │ B Chan  │◀────────────└──────────┘            └─────────┘                 │
│  └─────────┘              ┌──────────┐                                      │
│                           │STATUS_REG│                                      │
│                           │(0x04, R) │                                      │
│                           └──────────┘                                      │
└─────────────────────────────────────────────────────────────────────────────┘
```

### ✍️ Write FSM (5 States, One-Hot)

- **WR_IDLE** (4'b0001): Accept AW and/or W.
- **WR_ADDR_ACCEPTED** (4'b0010): AW accepted, wait for W.
- **WR_DATA_ACCEPTED** (4'b0100): W accepted, wait for AW.
- **WR_RESP_PENDING** (4'b1000): Both accepted, send B response.
- **WR_ERROR** (4'b0000): Illegal state recovery.

### 📖 Read FSM (3 States, One-Hot)

- **RD_IDLE** (3'b001): Accept AR.
- **RD_ADDR_ACCEPTED** (3'b010): AR accepted, hold data, wait RREADY.
- **RD_ERROR** (3'b000): Illegal state recovery.

## 🧰 Tools and Environment

| Tool | Version | Purpose |
|---|---|---|
| SystemVerilog | IEEE 1800-2017 | RTL Design Language |
| Verilator | 5.0+ | Lint/Synthesis check (PASS) |
| iverilog | 12+ | Syntax check (PASS) |
| GTKWave | 3.3+ | Waveform viewing (if testbench) |

## 📊 Implementation Status

| Stage | Status | Notes |
|---|---|---|
| Specification Analysis | ✅ Complete | Documented in problem-statement/ |
| Architecture Planning | ✅ Complete | Block diagram, FSMs documented |
| RTL Implementation | ✅ Complete | `rtl/axi4_lite_slave.sv` |
| RTL Review | ✅ Complete | `review/rtl_review_report.md` |
| Verilator Lint | ✅ PASS | Zero warnings/errors |
| iverilog Syntax | ✅ PASS | Clean compilation |
| Skill Compliance | ✅ 100% | All 4 skills fully followed |

## 🧠 VLSI Agent Kit Skills — 100% Compliance

### 💻 systemverilog-coding

- `logic` everywhere, no `reg`/`wire`.
- `always_ff` + `<=` for sequential.
- `always_comb` + default assign for combinational.
- `initial assert` parameter validation with `$fatal`.
- Single driver per signal enforced.

### 🔄 fsm-design

- Three-process FSM (sequential, next-state, output).
- Default assignments before `case` in all comb blocks.
- One-hot encoding for FPGA (≤32 states).
- `$onehot()` and `state inside {...}` SVA assertions.
- ERROR states for illegal state recovery.
- Handshake outputs driven by FSM output blocks.

### 🔗 axi-protocols

- VALID not dependent on READY (no combinational VALID→READY path).
- VALID stable until READY (SVA verified).
- Write response after both AW+W accepted.
- Read data after AR accepted.
- Proper BRESP/RRESP: OKAY, SLVERR, DECERR.
- Separate read/write FSMs.
- Register outputs for timing.

### 🧹 clean-rtl

- `default_nettype none` at file top.
- i_/o_ port naming convention.
- Port ordering: clk, rst, ctrl in, data in, ctrl out, data out.
- No magic numbers (localparams for all constants).
- Inline SVA assertions in synthesis translate_off.
- Active-low async reset (`rst_n`).
- Module header with Description block.

## ⚠️ Limitations

1. **No Testbench**: Verification not in scope for this practical.
2. **No Formal Verification**: SVA assertions in translate_off only.
3. **No EXOKAY**: Exclusive access not supported.
4. **Fixed Register Count**: Hardcoded 2 registers per spec.
5. **Single Clock Domain**: No CDC considerations.
6. **No Security Features**: No trustzone, no privilege levels.

## 📚 References

- ARM AMBA AXI4-Lite Protocol Specification.
- IEEE 1800-2017 SystemVerilog LRM.
- VLSI Agent Kit Skills: `systemverilog-coding`, `fsm-design`, `axi-protocols`, `clean-rtl`.

## 🙏 Acknowledgement

The RTL design workflow uses [VLSI-agkit](https://github.com/KishoreDamam/VLSI-agkit), created by [Kishore Damam](https://github.com/KishoreDamam). Credit for the agent kit and its underlying work belongs to its original author.

---

<p align="center">
  <b>Explore the source, inspect the architecture, and reproduce the practical.</b>
</p>
