//-----------------------------------------------------------------------------
// Module: interrupt_controller
// Description: Programmable Interrupt Aggregation Peripheral with 8 sources.
//              Supports enable control, pending tracking, clear-by-write,
//              and status reporting via a simple register interface.
//-----------------------------------------------------------------------------
`ifdef VERILATOR
/* verilator lint_off UNUSEDSIGNAL */  // reg_wdata[31:8], reg_read intentional for bus compatibility
/* verilator lint_off SYNCASYNCNET */    // rst_n used in async reset and sync assertions (SVA disable iff)
`endif
module interrupt_controller #(
    parameter NUM_SOURCES = 8,
    parameter ADDR_WIDTH  = 4,
    parameter DATA_WIDTH  = 32
) (
    // Clock and Reset
    input  logic                    clk,
    input  logic                    rst_n,

    // Interrupt Sources from Peripherals (level-sensitive)
    input  logic [NUM_SOURCES-1:0]  irq_sources,

    // Simple Register Bus Interface
    input  logic [ADDR_WIDTH-1:0]   reg_addr,
    input  logic [DATA_WIDTH-1:0]   reg_wdata,  // Upper bits unused (8-bit register width)
    input  logic                    reg_write,
    input  logic                    reg_read,   // Unused (reads are combinational)
    output logic [DATA_WIDTH-1:0]   reg_rdata,
    output logic                    reg_ready,

    // Processor Interrupt Output
    output logic                    irq_out
);

    //-------------------------------------------------------------------------
    // Local Parameters - Register Address Map
    //-------------------------------------------------------------------------
    localparam logic [ADDR_WIDTH-1:0] ADDR_IER = 4'h0;  // Interrupt Enable Register (R/W)
    localparam logic [ADDR_WIDTH-1:0] ADDR_IPR = 4'h4;  // Interrupt Pending Register (R)
    localparam logic [ADDR_WIDTH-1:0] ADDR_ICR = 4'h8;  // Interrupt Clear Register (W)
    localparam logic [ADDR_WIDTH-1:0] ADDR_ISR = 4'hC;  // Interrupt Status Register (R)

    //-------------------------------------------------------------------------
    // Signal Declarations
    //-------------------------------------------------------------------------
    logic [NUM_SOURCES-1:0] ier_reg;      // Interrupt Enable Register
    logic [NUM_SOURCES-1:0] ipr_reg;      // Interrupt Pending Register
    logic [NUM_SOURCES-1:0] ipr_next;     // Next pending state
    logic [NUM_SOURCES-1:0] clear_mask;   // Bits to clear (from ICR write)
    logic [NUM_SOURCES-1:0] enabled_pending; // Enabled & pending
    logic                     write_ier;  // Write to IER
    logic                     write_icr;  // Write to ICR

    //-------------------------------------------------------------------------
    // Register Write Decode
    //-------------------------------------------------------------------------
    assign write_ier = reg_write && (reg_addr == ADDR_IER);
    assign write_icr = reg_write && (reg_addr == ADDR_ICR);
    assign clear_mask = write_icr ? reg_wdata[NUM_SOURCES-1:0] : '0;

    //-------------------------------------------------------------------------
    // Combinational Logic - Next Pending State
    //-------------------------------------------------------------------------
    // Pending updates: new interrupts arrive (level-sampled), clears applied
    // New pending = (current_pending | new_sources) & ~clear_mask & enabled
    always_comb begin
        ipr_next = (ipr_reg | irq_sources) & ~clear_mask & ier_reg;
        enabled_pending = ipr_reg & ier_reg;
    end

    //-------------------------------------------------------------------------
    // Sequential Logic - Registers
    //-------------------------------------------------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ier_reg <= '0;
            ipr_reg <= '0;
        end else begin
            // Interrupt Enable Register (R/W)
            if (write_ier) begin
                ier_reg <= reg_wdata[NUM_SOURCES-1:0];
            end

            // Interrupt Pending Register - updated every cycle
            ipr_reg <= ipr_next;
        end
    end

    //-------------------------------------------------------------------------
    // Register Read Logic
    //-------------------------------------------------------------------------
    always_comb begin
        reg_rdata = '0;
        unique case (reg_addr)
            ADDR_IER: reg_rdata = {{(DATA_WIDTH-NUM_SOURCES){1'b0}}, ier_reg};
            ADDR_IPR: reg_rdata = {{(DATA_WIDTH-NUM_SOURCES){1'b0}}, ipr_reg};
            ADDR_ICR: reg_rdata = '0;  // Write-only, reads as 0
            ADDR_ISR: reg_rdata = {{(DATA_WIDTH-NUM_SOURCES){1'b0}}, enabled_pending};
            default:  reg_rdata = '0;
        endcase
    end

    //-------------------------------------------------------------------------
    // Output Logic
    //-------------------------------------------------------------------------
    assign reg_ready = 1'b1;  // Zero wait states
    assign irq_out   = |enabled_pending;  // Assert if any enabled interrupt pending

    //-------------------------------------------------------------------------
    // Assertions (Simulation Only) - Requires SVA support (Verilator, VCS, Questa)
    //-------------------------------------------------------------------------
    // synthesis translate_off
    `ifdef ASSERTIONS_ON

    // Reset behavior
    property p_reset_clears_registers;
        @(posedge clk) !rst_n |-> (ier_reg == '0 && ipr_reg == '0);
    endproperty
    assert property (p_reset_clears_registers) else $error("Reset did not clear registers");

    // Pending only set for enabled sources (check each bit)
    property p_pending_only_enabled;
        @(posedge clk) disable iff (!rst_n)
            (|(irq_sources & ~ier_reg)) |-> ##1 (|(ipr_reg & ~ier_reg)) == 1'b0;
    endproperty
    assert property (p_pending_only_enabled) else $error("Pending set for disabled source");

    // Clear removes pending bits
    property p_clear_removes_pending;
        @(posedge clk) disable iff (!rst_n)
            write_icr |-> ##1 (|(ipr_reg & clear_mask)) == 1'b0;
    endproperty
    assert property (p_clear_removes_pending) else $error("Clear did not remove pending bits");

    // IRQ output reflects enabled & pending
    property p_irq_output_correct;
        @(posedge clk) disable iff (!rst_n)
            irq_out == |(ipr_reg & ier_reg);
    endproperty
    assert property (p_irq_output_correct) else $error("IRQ output mismatch");

    // No pending bits without enable
    property p_no_phantom_irq;
        @(posedge clk) disable iff (!rst_n)
            irq_out |-> (|(ipr_reg & ier_reg)) == 1'b1;
    endproperty
    assert property (p_no_phantom_irq) else $error("IRQ asserted without enabled pending");

    `endif
    // synthesis translate_on

endmodule
