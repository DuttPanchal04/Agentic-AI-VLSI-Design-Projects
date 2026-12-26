# Design Decisions & Rationale

## 1. Interrupt Sensitivity: Level vs Edge

**Decision**: Level-sensitive sampling

**Rationale**:
- Most peripheral interrupts are level-held until serviced
- Simpler hardware (no edge detection logic)
- Matches ARM GIC, RISC-V PLIC behavior
- Clear-by-write naturally handles level signals

**Alternative Considered**: Edge-triggered with flip-flop sampling
- Rejected: Adds synchronizer flip-flops, more complex clear logic

---

## 2. Clear Mechanism: Write-1-to-Clear (W1C)

**Decision**: Dedicated ICR register, write 1 to clear

**Rationale**:
- Industry standard (ARM, RISC-V, x86)
- Atomic: no read-modify-write race
- Software can clear multiple bits in one write
- Hardware continues sampling during clear

**Alternatives Considered**:
- Read-to-clear: Rejected (side effects on debug reads)
- Separate clear per bit: Rejected (address space waste)
- Self-clear on read: Rejected (loses interrupts during debug)

---

## 3. Register Bus: Simple Synchronous

**Decision**: 4-signal interface (addr, wdata, write, read) with combinational read

**Rationale**:
- Minimal interface, easy to bridge to any bus (APB, AXI-Lite, Wishbone)
- Zero wait states (`reg_ready` always 1)
- 32-bit data width matches processor buses
- Upper 24 bits zero-padded for alignment

**Alternatives Considered**:
- APB native: Rejected (adds dependency, more signals)
- AXI-Lite native: Rejected (overkill for 4 registers)
- Ready/valid handshake: Rejected (unnecessary for single-cycle)

---

## 4. Reset Strategy: Asynchronous Active-Low

**Decision**: `rst_n` async reset on all flip-flops

**Rationale**:
- ASIC best practice: reliable power-on reset
- Immediate effect, no clock cycles needed
- Compatible with synthesis tools (maps to FF async clear pin)
- Simpler than sync reset for this design

**FPGA Note**: For FPGA, sync reset preferred but async works with proper constraints

---

## 5. Pending Register Update Policy

**Decision**: Update every cycle: `IPR = (IPR | IRQ_SRC) & ~CLR & IER`

**Rationale**:
- Continuous monitoring while SW accesses registers
- Level-sensitive: interrupt re-asserted if source stays high
- Clear only suppresses for one cycle if source remains asserted
- Simple, predictable, no hidden state

**Edge Case**: SW clears while HW asserts same cycle
- Clear wins for that cycle (CLR applied after OR)
- Next cycle: re-sampled if source still asserted
- Correct for level-sensitive semantics

---

## 6. IRQ Output: Combinational OR of Enabled & Pending

**Decision**: `irq_out = |(IPR & IER)` (pure combinational)

**Rationale**:
- Zero latency notification
- No additional register stage needed
- Processor can poll IPR/ISR for details
- Standard interrupt controller behavior

**Alternative**: Registered IRQ output
- Rejected: Adds 1-cycle latency, no benefit for this design

---

## 6. Register Width: 32-bit Data Bus, 8-bit Registers

**Decision**: 32-bit `reg_wdata`/`reg_rdata`, 8-bit internal registers

**Rationale**:
- Matches 32-bit processor buses (ARM, RISC-V, MIPS)
- Natural alignment (registers at 0x0, 0x4, 0x8, 0xC)
- Upper bits zero-padded on read, ignored on write
- Future-proof for wider interrupt controllers

---

## 7. Address Map: 4-byte Aligned

**Decision**: 0x0, 0x4, 0x8, 0xC (4-byte spacing)

**Rationale**:
- Standard 32-bit register alignment
- Compatible with ARM AArch32/AArch64, RISC-V
- `reg_addr[1:0]` always 2'b00 (ignored)
- Easy to extend to 16 registers in 64-byte space

---

## 8. ISR Register: Enabled & Pending

**Decision**: `ISR = IPR & IER` (read-only)

**Rationale**:
- Software often needs "which enabled interrupts are pending"
- Avoids SW AND operation
- Single register read for interrupt handler dispatch
- Read-only: no write path needed

---

## 9. Parameterization

**Decision**: Three parameters with defaults

```systemverilog
parameter int NUM_SOURCES = 8;
parameter int ADDR_WIDTH  = 4;
parameter int DATA_WIDTH  = 32;
```

**Rationale**:
- `NUM_SOURCES`: Easy to scale to 16/32 sources
- `ADDR_WIDTH`: Supports larger register maps
- `DATA_WIDTH`: Supports 64-bit data buses
- Defaults match current requirements

---

## 10. SVA Assertions (Guarded)

**Decision**: 5 assertions under `ASSERTIONS_ON` macro

**Assertions**:
1. Reset clears all registers
2. Disabled sources never set pending
3. Clear removes pending bits
4. IRQ output matches enabled & pending
5. No phantom IRQ without enabled pending

**Rationale**:
- Formal verification ready
- Simulation checking without synthesis impact
- Guarded for tools without SVA support (Icarus, Yosys)

---

## 11. Verilator Lint Pragmas

**Decision**: Suppress 2 intentional warnings

```systemverilog
`ifdef VERILATOR
/* verilator lint_off UNUSEDSIGNAL */  // reg_wdata[31:8], reg_read
/* verilator lint_off SYNCASYNCNET */    // rst_n async + sync SVA
`endif
```

**Rationale**:
- `UNUSEDSIGNAL`: Upper 24 bits of 32-bit bus are intentionally unused (alignment)
- `SYNCASYNCNET`: `rst_n` used in async reset (correct) and SVA `disable iff` (standard)
- Pragmas guarded by `VERILATOR` macro for portability

---

## 12. Yosys Synthesis: Verilog-2001 Version

**Decision**: Separate synthesis file without SystemVerilog features

**Changes from SV**:
- `logic` → `wire`/`reg`
- `always_comb` → `always @*`
- `always_ff` → `always @(posedge clk or negedge rst_n)`
- `localparam logic` → `localparam`
- `unique case` → `case`
- `{N{1'b0}}` → explicit concatenation

**Rationale**:
- Yosys 0.9 has limited SystemVerilog support
- Verilog-2001 is universally supported
- Behavioral equivalence maintained
- Original SV file preserved for simulation/verification

---

## 13. Testbench Design

**Decision**: Self-checking procedural testbench with tasks

**Features**:
- `reg_write_task` / `reg_read_task` for bus transactions
- Explicit state isolation between tests (clear pending)
- Assertion-style checks with `$error` (not SV `assert`)
- Timeout watchdog

**Rationale**:
- Runs on Icarus Verilog (no UVM needed)
- Clear pass/fail output
- Tests map 1:1 to requirements

---

## Summary Table

| # | Decision | Key Rationale |
|---|----------|---------------|
| 1 | Level-sensitive | Matches peripheral behavior, simpler |
| 2 | Write-1-to-clear | Standard, atomic, no RMW race |
| 3 | Simple sync bus | Bridgeable to any protocol |
| 4 | Async active-low reset | ASIC best practice |
| 5 | Continuous IPR update | HW monitors while SW accesses |
| 6 | Combinational IRQ | Zero latency |
| 7 | 32-bit bus, 8-bit regs | Processor alignment |
| 8 | 4-byte address spacing | Standard alignment |
| 9 | ISR = IPR & IER | SW convenience |
| 10 | 3 parameters | Scalability |
| 11 | 5 guarded SVA | Formal/sim verification |
| 12 | 2 lint pragmas | Intentional constructs |
| 13 | Verilog-2001 for Yosys | Tool compatibility |
| 14 | Self-checking TB | Portable, clear results |