# Requirement Analysis: Programmable Interrupt Aggregation Peripheral

## 1. Functional Requirements Breakdown

### 1.1 Core Functions
| ID | Function | Description |
|----|----------|-------------|
| F1 | Interrupt Collection | Monitor 8 independent hardware interrupt sources |
| F2 | Enable Control | Software-programmable enable/disable per interrupt source |
| F3 | Pending Tracking | Maintain pending status for each interrupt source |
| F4 | Clear Mechanism | Software can clear selected pending interrupts |
| F5 | Processor Notification | Generate single interrupt output when any enabled interrupt is pending |
| F6 | Register Interface | Memory-mapped register access for software control |

### 1.2 Derived Requirements
| ID | Requirement | Rationale |
|----|-------------|-----------|
| D1 | Edge/Level Detection | Interrupt sources may be level-sensitive (hold until cleared) |
| D2 | Atomic Read-Modify-Write | Avoid race conditions between HW sampling and SW clearing |
| D3 | Interrupt Output Logic | `irq_out = |(pending & enabled)` - combinational, immediate |
| D4 | Register Width | 8 bits (one per source) - matches 8 interrupt sources |
| D5 | Address Map | 4 registers × 4 bytes = 16 bytes address space |

## 2. Interface Design

### 2.1 Port List
```systemverilog
module interrupt_controller #(
    parameter int NUM_SOURCES = 8,
    parameter int ADDR_WIDTH = 4
) (
    input  logic                    clk,
    input  logic                    rst_n,
    
    // Interrupt sources from peripherals
    input  logic [NUM_SOURCES-1:0]  irq_sources,
    
    // Simple register bus interface
    input  logic [ADDR_WIDTH-1:0]   reg_addr,
    input  logic [31:0]             reg_wdata,
    input  logic                    reg_write,
    input  logic                    reg_read,
    output logic [31:0]             reg_rdata,
    output logic                    reg_ready,
    
    // Processor interrupt output
    output logic                    irq_out
);
```

### 2.2 Register Map
| Offset | Name | Access | Width | Description |
|--------|------|--------|-------|-------------|
| 0x0 | IER | R/W | 8 | Interrupt Enable Register |
| 0x4 | IPR | R | 8 | Interrupt Pending Register |
| 0x8 | ICR | W | 8 | Interrupt Clear Register (write 1 to clear) |
| 0xC | ISR | R | 8 | Interrupt Status Register (enabled & pending) |

## 3. Architecture

### 3.1 Block Diagram
```
                    ┌─────────────────────────────────────┐
                    │      Interrupt Controller           │
                    │                                     │
   irq_sources ────►│  [Sync/Edge Detect]                 │
   [7:0]            │        │                            │
                    │        ▼                            │
                    │  ┌─────────┐     ┌─────────┐        │
                    │  │ Pending │◄────│  Clear  │        │
                    │  │ Register│     │  Logic  │        │
                    │  └────┬────┘     └────┬────┘        │
                    │       │               │              │
                    │       ▼               │              │
                    │  ┌─────────┐          │              │
                    │  │ Enable  │──────────┘              │
                    │  │ Register│                         │
                    │  └────┬────┘                         │
                    │       │                              │
                    │       ▼                              │
                    │  ┌─────────┐                         │
                    │  │ AND +   │                         │
                    │  │ OR Reduce│                        │
                    │  └────┬────┘                         │
                    │       │                              │
                    ▼       ▼                              ▼
                 irq_out  reg_rdata                    (to processor)
```

### 3.2 Key Design Decisions

| Decision | Choice | Justification |
|----------|--------|---------------|
| Reset Style | Asynchronous active-low | Standard for ASIC, reliable power-on |
| Interrupt Sampling | Level-sensitive, sampled every cycle | Simple, matches typical peripheral behavior |
| Clear Mechanism | Write-1-to-clear (W1C) | Standard pattern, avoids read-modify-write races |
| Register Bus | Simple sync read/write with ready | Minimal, easy to bridge to APB/AXI-Lite |
| Interrupt Output | Combinational OR of (pending & enabled) | Immediate notification, zero latency |
| Concurrency | HW sampling and SW access in same cycle | Pending updated after SW clear in same cycle |

## 4. Behavioral Specification

### 4.1 Interrupt Pending Update Logic
```
pending_next = (pending | irq_sources) & ~clear_mask & enabled
```
Where:
- `irq_sources`: Current cycle interrupt inputs (level-sensitive)
- `clear_mask`: Bits written to ICR (write-1-to-clear)
- `enabled`: IER register contents

### 4.2 Register Access
- **Read**: Combinational, returns register value based on address
- **Write**: Sequential, updates IER on write to 0x0, triggers clear on write to 0x8
- **Ready**: Always asserted (zero wait states)

### 4.3 Interrupt Output
```
irq_out = |(pending & enabled)
```

## 5. Verification Considerations

### 5.1 Key Properties to Verify
1. Reset clears all registers and pending bits
2. Enabled interrupt source sets pending bit
3. Disabled interrupt source does not set pending bit
4. Write-1-to-clear clears pending bit
5. Interrupt output asserts when any enabled+pending
6. Interrupt output deasserts when no enabled+pending
7. Concurrent HW interrupt and SW clear handled correctly
8. Register read returns correct values

### 5.2 Edge Cases
- Simultaneous interrupt assertion and clear on same bit
- Multiple interrupt sources asserted simultaneously
- Rapid enable/disable toggling
- Back-to-back register accesses