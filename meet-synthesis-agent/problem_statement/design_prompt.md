# Design Prompt for RTL Design Workflow

## Task

Design a **Programmable Interrupt Aggregation Peripheral** in SystemVerilog based on the following requirements:

### Requirements Analysis

1. **8 independent interrupt sources** - Hardware inputs from peripherals
2. **Software-controlled enablement** - Register to enable/disable each interrupt source
3. **Pending interrupt tracking** - Register to track which interrupts are pending
4. **Interrupt clearing** - Software can clear selected pending interrupts
5. **Processor notification** - Single interrupt output to processor when any enabled interrupt is pending
6. **Concurrent operation** - Hardware continues monitoring while software accesses registers
7. **Predictable reset behavior** - Clean state after reset
8. **Resource-conscious design** - Small, efficient implementation

### Interface Requirements

Design a simple register-mapped interface suitable for processor bus connection:
- Clock and active-low asynchronous reset
- Simple register read/write interface (address, data, write enable, read enable)
- 8 interrupt input signals
- Single interrupt output to processor

### Register Map (Derived)

| Address | Register | Description |
|---------|----------|-------------|
| 0x00    | IER      | Interrupt Enable Register (R/W) - 8 bits, one per source |
| 0x04    | IPR      | Interrupt Pending Register (Read-only) - 8 bits |
| 0x08    | ICR      | Interrupt Clear Register (Write-only) - 8 bits, write 1 to clear |
| 0x0C    | ISR      | Interrupt Status Register (Read-only) - enabled & pending |

### Behavioral Requirements

1. **Interrupt Sampling**: On each clock cycle, sample the 8 interrupt inputs. If an interrupt source is asserted and enabled, set the corresponding pending bit.
2. **Interrupt Clearing**: Software writes to ICR with 1s to clear corresponding pending bits.
3. **Interrupt Output**: Assert interrupt output when any enabled interrupt is pending (IPR & IER != 0).
4. **Register Access**: Support concurrent read/write during interrupt sampling.
4. **Reset**: All registers clear to 0 on reset.

### Design Constraints

- Use SystemVerilog with `clean-rtl` and `systemverilog-coding` best practices
- Parameterize for easy modification (though fixed at 8 sources for this design)
- Single clock domain, asynchronous active-low reset
- No latches, clean synthesis
- Add assertions for key invariants

### Deliverables

1. SystemVerilog RTL module: `interrupt_controller.sv`
2. Architecture documentation
3. Design decisions rationale