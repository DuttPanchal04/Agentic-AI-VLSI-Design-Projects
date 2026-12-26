# RTL Implementation Explanation

## File: `rtl/interrupt_controller.sv`

### Module Declaration

```systemverilog
module interrupt_controller #(
    parameter int NUM_SOURCES = 8,
    parameter int ADDR_WIDTH  = 4,
    parameter int DATA_WIDTH  = 32
) (
    input  logic                    clk,
    input  logic                    rst_n,
    input  logic [NUM_SOURCES-1:0]  irq_sources,
    input  logic [ADDR_WIDTH-1:0]   reg_addr,
    input  logic [DATA_WIDTH-1:0]   reg_wdata,
    input  logic                    reg_write,
    input  logic                    reg_read,
    output logic [DATA_WIDTH-1:0]   reg_rdata,
    output logic                    reg_ready,
    output logic                    irq_out
);
```

**Parameters**:
- `NUM_SOURCES`: Number of interrupt sources (default 8)
- `ADDR_WIDTH`: Register address bus width (default 4)
- `DATA_WIDTH`: Register data bus width (default 32)

**Ports**:
- `clk`/`rst_n`: Clock and async active-low reset
- `irq_sources`: 8-bit interrupt request inputs
- Register bus: `reg_addr`, `reg_wdata`, `reg_write`, `reg_read`, `reg_rdata`, `reg_ready`
- `irq_out`: Processor interrupt output

---

### Local Parameters (Register Map)

```systemverilog
localparam logic [ADDR_WIDTH-1:0] ADDR_IER = 4'h0;  // R/W
localparam logic [ADDR_WIDTH-1:0] ADDR_IPR = 4'h4;  // R
localparam logic [ADDR_WIDTH-1:0] ADDR_ICR = 4'h8;  // W
localparam logic [ADDR_WIDTH-1:0] ADDR_ISR = 4'hC;  // R
```

---

### Signal Declarations

```systemverilog
logic [NUM_SOURCES-1:0] ier_reg;       // Interrupt Enable Register
logic [NUM_SOURCES-1:0] ipr_reg;       // Interrupt Pending Register
logic [NUM_SOURCES-1:0] ipr_next;      // Next pending state (comb)
logic [NUM_SOURCES-1:0] clear_mask;    // Bits to clear this cycle
logic [NUM_SOURCES-1:0] enabled_pending; // IPR & IER
logic                     write_ier;   // Write enable for IER
logic                     write_icr;   // Write enable for ICR
```

---

### Register Write Decode (Combinational)

```systemverilog
assign write_ier = reg_write && (reg_addr == ADDR_IER);
assign write_icr = reg_write && (reg_addr == ADDR_ICR);
assign clear_mask = write_icr ? reg_wdata[NUM_SOURCES-1:0] : '0;
```

- `write_ier`: Asserted when writing to address 0x0
- `write_icr`: Asserted when writing to address 0x8
- `clear_mask`: Lower 8 bits of write data when ICR write, else 0

---

### Next-State Logic for IPR (Combinational)

```systemverilog
always_comb begin
    ipr_next = (ipr_reg | irq_sources) & ~clear_mask & ier_reg;
    enabled_pending = ipr_reg & ier_reg;
end
```

**Logic Breakdown**:
1. `ipr_reg | irq_sources`: New interrupts arrive (OR with current pending)
2. `& ~clear_mask`: Apply write-1-to-clear (bits written to ICR)
3. `& ier_reg`: Gate by enable register (disabled sources never pend)
4. `enabled_pending`: IPR & IER for IRQ output and ISR

**Per-Source Equation**:
```
ipr_next[i] = (ipr_reg[i] | irq_sources[i]) & ~clear_mask[i] & ier_reg[i]
```

---

### Sequential Registers

```systemverilog
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        ier_reg <= '0;
        ipr_reg <= '0;
    end else begin
        if (write_ier) begin
            ier_reg <= reg_wdata[NUM_SOURCES-1:0];
        end
        ipr_reg <= ipr_next;
    end
end
```

**IER Register**:
- Async reset to 0
- Updates on IER write (address 0x0)
- Takes lower 8 bits of `reg_wdata`

**IPR Register**:
- Async reset to 0
- Updates **every cycle** with `ipr_next`
- Continuous monitoring of interrupt sources

---

### Register Read Logic (Combinational)

```systemverilog
always_comb begin
    reg_rdata = '0;
    unique case (reg_addr)
        ADDR_IER: reg_rdata = {{(DATA_WIDTH-NUM_SOURCES){1'b0}}, ier_reg};
        ADDR_IPR: reg_rdata = {{(DATA_WIDTH-NUM_SOURCES){1'b0}}, ipr_reg};
        ADDR_ICR: reg_rdata = '0;  // Write-only
        ADDR_ISR: reg_rdata = {{(DATA_WIDTH-NUM_SOURCES){1'b0}}, enabled_pending};
        default:  reg_rdata = '0;
    endcase
end
```

- **Combinational read**: Zero latency, `reg_ready` always 1
- **Upper bits**: Zero-padded to `DATA_WIDTH`
- **ICR**: Write-only, reads as 0
- **ISR**: Returns `enabled_pending` (IPR & IER)

---

### Output Logic

```systemverilog
assign reg_ready = 1'b1;  // Zero wait states
assign irq_out   = |enabled_pending;  // OR reduction
```

- `reg_ready`: Always asserted (single-cycle bus)
- `irq_out`: Asserted if any enabled interrupt is pending

---

### Assertions (Simulation Only)

```systemverilog
// synthesis translate_off
`ifdef ASSERTIONS_ON

property p_reset_clears_registers;
    @(posedge clk) !rst_n |-> (ier_reg == '0 && ipr_reg == '0);
endproperty

property p_pending_only_enabled;
    @(posedge clk) disable iff (!rst_n)
        (|(irq_sources & ~ier_reg)) |-> ##1 (|(ipr_reg & ~ier_reg)) == 1'b0;
endproperty

property p_clear_removes_pending;
    @(posedge clk) disable iff (!rst_n)
        write_icr |-> ##1 (|(ipr_reg & clear_mask)) == 1'b0;
endproperty

property p_irq_output_correct;
    @(posedge clk) disable iff (!rst_n)
        irq_out == |(ipr_reg & ier_reg);
endproperty

property p_no_phantom_irq;
    @(posedge clk) disable iff (!rst_n)
        irq_out |-> (|(ipr_reg & ier_reg)) == 1'b1;
endproperty

`endif
// synthesis translate_on
```

**Assertions**:
1. `p_reset_clears_registers`: Reset clears IER and IPR
2. `p_pending_only_enabled`: Disabled sources never set pending
3. `p_clear_removes_pending`: ICR write clears selected bits
4. `p_irq_output_correct`: IRQ output matches IPR & IER
5. `p_no_phantom_irq`: IRQ never asserted without enabled pending

**Guards**:
- `// synthesis translate_off` / `on`: Excluded from synthesis
- `` `ifdef ASSERTIONS_ON ``: Enabled only when macro defined
- `disable iff (!rst_n)`: Disabled during reset

---

### Coding Style Compliance

| Rule | Compliance |
|------|------------|
| `logic` for all signals | ✅ |
| `always_ff` for sequential | ✅ |
| `always_comb` for combinational | ✅ |
| Non-blocking (`<=`) in sequential | ✅ |
| Blocking (`=`) in combinational | ✅ |
| Default assignments in comb | ✅ |
| Async reset in `always_ff` | ✅ |
| No `reg`/`wire` in new code | ✅ |
| Named parameters, no magic numbers | ✅ |
| `unique case` for full coverage | ✅ |
| Verilator lint clean | ✅ (with pragmas) |

---

## Synthesis Version: `synthesis/yosys/interrupt_controller_synth.v`

### Key Differences for Yosys 0.9

| Original (SV) | Synthesis (Verilog-2001) |
|---------------|--------------------------|
| `logic` | `wire`/`reg` |
| `always_comb` | `always @*` |
| `always_ff @(posedge clk or negedge rst_n)` | `always @(posedge clk or negedge rst_n)` |
| `localparam logic` | `localparam` |
| `unique case` | `case` |
| `'0` | `{N{1'b0}}` or explicit width |
| `parameter int` | `parameter` |
| Assertions | Removed (guarded) |

### Behavioral Equivalence
- Identical functionality
- Same register behavior
- Same combinational logic
- Same reset behavior
- Verified by Icarus simulation of both versions