//-----------------------------------------------------------------------------
// Module: interrupt_controller (Yosys synthesis compatible version)
// Description: Programmable Interrupt Aggregation Peripheral with 8 sources.
//              Verilog-2001 compatible for Yosys synthesis.
//-----------------------------------------------------------------------------
module interrupt_controller #(
    parameter NUM_SOURCES = 8,
    parameter ADDR_WIDTH  = 4,
    parameter DATA_WIDTH  = 32
) (
    // Clock and Reset
    input  wire                    clk,
    input  wire                    rst_n,

    // Interrupt Sources from Peripherals (level-sensitive)
    input  wire [NUM_SOURCES-1:0]  irq_sources,

    // Simple Register Bus Interface
    input  wire [ADDR_WIDTH-1:0]   reg_addr,
    input  wire [DATA_WIDTH-1:0]   reg_wdata,
    input  wire                    reg_write,
    input  wire                    reg_read,
    output reg  [DATA_WIDTH-1:0]   reg_rdata,
    output wire                    reg_ready,

    // Processor Interrupt Output
    output wire                    irq_out
);

    //-------------------------------------------------------------------------
    // Local Parameters - Register Address Map
    //-------------------------------------------------------------------------
    localparam ADDR_IER = 4'h0;  // Interrupt Enable Register (R/W)
    localparam ADDR_IPR = 4'h4;  // Interrupt Pending Register (R)
    localparam ADDR_ICR = 4'h8;  // Interrupt Clear Register (W)
    localparam ADDR_ISR = 4'hC;  // Interrupt Status Register (R)

    //-------------------------------------------------------------------------
    // Signal Declarations
    //-------------------------------------------------------------------------
    reg [NUM_SOURCES-1:0] ier_reg;      // Interrupt Enable Register
    reg [NUM_SOURCES-1:0] ipr_reg;      // Interrupt Pending Register
    reg [NUM_SOURCES-1:0] ipr_next;     // Next pending state
    reg [NUM_SOURCES-1:0] clear_mask;   // Bits to clear (from ICR write)
    reg [NUM_SOURCES-1:0] enabled_pending; // Enabled & pending
    reg                     write_ier;  // Write to IER
    reg                     write_icr;  // Write to ICR

    //-------------------------------------------------------------------------
    // Register Write Decode
    //-------------------------------------------------------------------------
    always @* begin
        write_ier = reg_write && (reg_addr == ADDR_IER);
        write_icr = reg_write && (reg_addr == ADDR_ICR);
        clear_mask = write_icr ? reg_wdata[NUM_SOURCES-1:0] : {NUM_SOURCES{1'b0}};
    end

    //-------------------------------------------------------------------------
    // Combinational Logic - Next Pending State
    //-------------------------------------------------------------------------
    // Pending updates: new interrupts arrive (level-sampled), clears applied
    // New pending = (current_pending | new_sources) & ~clear_mask & enabled
    always @* begin
        ipr_next = (ipr_reg | irq_sources) & ~clear_mask & ier_reg;
        enabled_pending = ipr_reg & ier_reg;
    end

    //-------------------------------------------------------------------------
    // Sequential Logic - Registers
    //-------------------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ier_reg <= {NUM_SOURCES{1'b0}};
            ipr_reg <= {NUM_SOURCES{1'b0}};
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
    always @* begin
        reg_rdata = {DATA_WIDTH{1'b0}};
        case (reg_addr)
            ADDR_IER: reg_rdata = {{(DATA_WIDTH-NUM_SOURCES){1'b0}}, ier_reg};
            ADDR_IPR: reg_rdata = {{(DATA_WIDTH-NUM_SOURCES){1'b0}}, ipr_reg};
            ADDR_ICR: reg_rdata = {DATA_WIDTH{1'b0}};  // Write-only, reads as 0
            ADDR_ISR: reg_rdata = {{(DATA_WIDTH-NUM_SOURCES){1'b0}}, enabled_pending};
            default:  reg_rdata = {DATA_WIDTH{1'b0}};
        endcase
    end

    //-------------------------------------------------------------------------
    // Output Logic
    //-------------------------------------------------------------------------
    assign reg_ready = 1'b1;  // Zero wait states
    assign irq_out   = |enabled_pending;  // Assert if any enabled interrupt pending

endmodule