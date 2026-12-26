# Architecture Documentation

## Programmable Interrupt Aggregation Peripheral

### Block Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                    interrupt_controller                         │
│                                                                 │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐      │
│  │  Register    │    │   Interrupt  │    │   IRQ        │      │
│  │  Interface   │───►│   Sampling   │───►│   Generation │      │
│  └──────────────┘    └──────────────┘    └──────────────┘      │
│        │                    │                    │               │
│        ▼                    ▼                    ▼               │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐      │
│  │ IER (8b R/W) │    │ IPR (8b RO)  │    │ irq_out      │      │
│  │ ICR (8b WO)  │    │ ICR (8b WO)  │    │              │      │
│  │ ISR (8b RO)  │    │              │    │              │      │
│  └──────────────┘    └──────────────┘    └──────────────┘      │
│                                                                 │
│  clk, rst_n ──► All sequential elements                         │
└─────────────────────────────────────────────────────────────────┘
```

### Signal Interfaces

#### Clock & Reset
| Signal | Direction | Description |
|--------|-----------|-------------|
| `clk` | Input | Rising-edge clock |
| `rst_n` | Input | Asynchronous active-low reset |

#### Interrupt Sources
| Signal | Direction | Width | Description |
|--------|-----------|-------|-------------|
| `irq_sources` | Input | 8 | Level-sensitive interrupt requests from peripherals |

#### Register Bus (Simple Synchronous)
| Signal | Direction | Width | Description |
|--------|-----------|-------|-------------|
| `reg_addr` | Input | 4 | Register address (0x0, 0x4, 0x8, 0xC) |
| `reg_wdata` | Input | 32 | Write data (lower 8 bits used) |
| `reg_write` | Input | 1 | Write strobe |
| `reg_read` | Input | 1 | Read strobe (combinational read) |
| `reg_rdata` | Output | 32 | Read data (upper 24 bits zero) |
| `reg_ready` | Output | 1 | Always 1 (zero wait states) |

#### Processor Interrupt
| Signal | Direction | Description |
|--------|-----------|-------------|
| `irq_out` | Output | Asserted when any enabled interrupt is pending |

---

### Register Map

| Address | Name | Access | Bits | Description |
|---------|------|--------|------|-------------|
| 0x0 | IER | R/W | 7:0 | Interrupt Enable Register. 1=enabled, 0=disabled |
| 0x4 | IPR | R | 7:0 | Interrupt Pending Register. 1=pending, 0=not pending |
| 0x8 | ICR | W | 7:0 | Interrupt Clear Register. Write 1 to clear pending bit |
| 0xC | ISR | R | 7:0 | Interrupt Status Register. IPR & IER (enabled & pending) |

---

### State Machine (Per-Source)

Each interrupt source implements a simple 2-state machine:

```
                    ┌─────────────────────┐
                    │                     │
                    ▼                     │
            ┌───────────────┐    irq_src  │
            │   INACTIVE    │────────────►│
            │  (pending=0)  │             │
            └───────────────┘             │
                    ▲                     │
                    │      IER=1          │
                    │  (enabled)          │
                    └─────────────────────┘
```

**Transitions:**
- `INACTIVE → ACTIVE`: `irq_sources[i] == 1 && IER[i] == 1`
- `ACTIVE → INACTIVE`: `ICR[i] == 1` (write-1-to-clear)
- Self-loop on `ACTIVE` while `irq_sources[i] == 1` (level-sensitive)

---

### Next-State Logic (Per Source)

```
ipr_next[i] = (ipr_reg[i] | irq_sources[i]) & ~clear_mask[i] & ier_reg[i]

where:
  clear_mask[i] = reg_write && (reg_addr == ADDR_ICR) && reg_wdata[i]
  ier_reg[i]    = IER register bit i
```

**Truth Table:**
| IPR | IRQ_SRC | CLR | IER | IPR_NEXT |
|-----|---------|-----|-----|----------|
| 0   | 0       | 0   | 0   | 0        |
| 0   | 0       | 0   | 1   | 0        |
| 0   | 1       | 0   | 0   | 0        |
| 0   | 1       | 0   | 1   | 1        |
| 1   | 0       | 0   | 0   | 0        |
| 1   | 0       | 0   | 1   | 1        |
| 1   | 1       | 0   | 0   | 0        |
| 1   | 1       | 0   | 1   | 1        |
| X   | X       | 1   | X   | 0        |

---

### IRQ Output Logic

```
enabled_pending[i] = ipr_reg[i] & ier_reg[i]
irq_out = |enabled_pending  // 8-input OR reduction
```

---

### Reset Behavior

| Register | Reset Value | Description |
|----------|-------------|-------------|
| IER | 8'h00 | All interrupts disabled |
| IPR | 8'h00 | No pending interrupts |
| Internal signals | 0 | All combinational signals reset via registers |

**Reset Type**: Asynchronous active-low (`rst_n`)
- Immediate effect on all flip-flops
- No clock cycles required for reset propagation
- Combinational outputs reflect reset state immediately

---

### Concurrency Model

| Activity | Timing | Notes |
|----------|--------|-------|
| Interrupt sampling | Every clock cycle | Level-sensitive, continuous |
| Register write | Next clock edge | Synchronous to `clk` |
| Register read | Combinational | Zero latency, `reg_ready` always 1 |
| Clear operation | Same cycle as write | Affects `ipr_next` immediately |

**HW/SW Race Handling:**
- HW interrupt arrival and SW clear in same cycle:
  - Clear takes priority for that cycle
  - If `irq_sources[i]` remains asserted, re-sampled next cycle
- This is correct for level-sensitive interrupts

---

### Design Parameters

```systemverilog
parameter int NUM_SOURCES = 8;    // Number of interrupt sources
parameter int ADDR_WIDTH  = 4;    // Register address width (supports 16 registers)
parameter int DATA_WIDTH  = 32;   // Register data bus width
```

**Current Configuration**: 8 sources, 4-bit address, 32-bit data
- Address space: 0x0-0xF (only 0x0, 0x4, 0x8, 0xC used)
- Data bus: 32-bit (upper 24 bits always 0 for reads, ignored for writes)

---

### Timing Constraints (for Physical Implementation)

| Constraint | Value | Notes |
|------------|-------|-------|
| Clock frequency | Target-dependent | No internal multi-cycle paths |
| Input delay (irq_sources) | 1-2 ns | Relative to `clk` |
| Output delay (irq_out) | 1-2 ns | Relative to `clk` |
| Register bus setup/hold | Standard | Synchronous interface |
| Reset recovery/removal | Standard | Async reset |

**Critical Path**: `irq_sources` → OR → AOI → AOI → OR → `irq_out` (~4-5 gate levels)
- No register-to-register paths exceed single cycle
- No false paths or multi-cycle exceptions needed

---

### Integration Guidelines

1. **Clock Domain**: Single clock domain, connect to system clock
2. **Reset**: Connect to system async reset (active-low)
3. **Interrupt Sources**: Connect peripheral IRQ outputs directly (level-sensitive)
4. **Register Bus**: Bridge to APB/AXI-Lite/Avalon via simple adapter
5. **IRQ Output**: Connect to processor interrupt controller (level-sensitive)

### Example APB Bridge (Conceptual)
```
APB → [APB2Simple] → interrupt_controller
                    → [Simple2NVIC] → Processor NVIC
```