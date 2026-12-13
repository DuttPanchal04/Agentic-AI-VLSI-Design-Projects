//-----------------------------------------------------------------------------
// Module: axi4_lite_slave
// Description: AXI4-Lite slave peripheral with two memory-mapped registers
//              CTRL_REG (0x00, R/W) and STATUS_REG (0x04, Read-only)
//-----------------------------------------------------------------------------
`default_nettype none

module axi4_lite_slave #(
    parameter int ADDR_WIDTH = 32,
    parameter int DATA_WIDTH = 32
) (
    // Clock and Reset
    input  logic                    i_clk,
    input  logic                    i_rst_n,

    // Write Address Channel - Control Inputs
    input  logic                    i_awvalid,
    output logic                    o_awready,
    // Write Address Channel - Data Inputs
    input  logic [ADDR_WIDTH-1:0]   i_awaddr,

    // Write Data Channel - Control Inputs
    input  logic                    i_wvalid,
    output logic                    o_wready,
    // Write Data Channel - Data Inputs
    input  logic [DATA_WIDTH-1:0]   i_wdata,
    input  logic [(DATA_WIDTH/8)-1:0] i_wstrb,

    // Write Response Channel - Control Outputs
    output logic                    o_bvalid,
    input  logic                    i_bready,
    // Write Response Channel - Data Outputs
    output logic [1:0]              o_bresp,

    // Read Address Channel - Control Inputs
    input  logic                    i_arvalid,
    output logic                    o_arready,
    // Read Address Channel - Data Inputs
    input  logic [ADDR_WIDTH-1:0]   i_araddr,

    // Read Data Channel - Control Outputs
    output logic                    o_rvalid,
    input  logic                    i_rready,
    // Read Data Channel - Data Outputs
    output logic [DATA_WIDTH-1:0]   o_rdata,
    output logic [1:0]              o_rresp
);

    //-------------------------------------------------------------------------
    // Parameter Validation
    //-------------------------------------------------------------------------
    initial begin
        assert (ADDR_WIDTH == 32)
            else $fatal(1, "axi4_lite_slave: ADDR_WIDTH must be 32 for AXI4-Lite");
        assert (DATA_WIDTH == 32)
            else $fatal(1, "axi4_lite_slave: DATA_WIDTH must be 32 for AXI4-Lite");
        assert (DATA_WIDTH % 8 == 0)
            else $fatal(1, "axi4_lite_slave: DATA_WIDTH must be byte-aligned");
    end

    //-------------------------------------------------------------------------
    // Local Parameters
    //-------------------------------------------------------------------------
    localparam logic [ADDR_WIDTH-1:0] CTRL_REG_ADDR   = 32'h0000_0000;
    localparam logic [ADDR_WIDTH-1:0] STATUS_REG_ADDR = 32'h0000_0004;
    localparam logic [DATA_WIDTH-1:0] STATUS_REG_VAL  = 32'hDEAD_BEEF;
    localparam logic [1:0]            RESP_OKAY       = 2'b00;
    localparam logic [1:0]            RESP_EXOKAY     = 2'b01;
    localparam logic [1:0]            RESP_SLVERR     = 2'b10;
    localparam logic [1:0]            RESP_DECERR     = 2'b11;

    //-------------------------------------------------------------------------
    // Type Definitions - One-Hot Encoding for FPGA Optimization
    //-------------------------------------------------------------------------
    typedef enum logic [3:0] {
        WR_IDLE             = 4'b0001,  // Waiting for AW and/or W
        WR_ADDR_ACCEPTED    = 4'b0010,  // AW accepted, waiting for W
        WR_DATA_ACCEPTED    = 4'b0100,  // W accepted, waiting for AW
        WR_RESP_PENDING     = 4'b1000,  // Both accepted, sending response
        WR_ERROR            = 4'b0000   // Illegal state recovery
    } wr_state_t;

    typedef enum logic [2:0] {
        RD_IDLE             = 3'b001,  // Waiting for AR
        RD_ADDR_ACCEPTED    = 3'b010,  // AR accepted, data ready, waiting for RREADY
        RD_ERROR            = 3'b000   // Illegal state recovery
    } rd_state_t;

    //-------------------------------------------------------------------------
    // Registers
    //-------------------------------------------------------------------------
    logic [DATA_WIDTH-1:0] ctrl_reg;
    logic [DATA_WIDTH-1:0] status_reg;

    //-------------------------------------------------------------------------
    // Write FSM Signals
    //-------------------------------------------------------------------------
    wr_state_t wr_state, wr_next_state;
    logic [ADDR_WIDTH-1:0] wr_addr_reg;
    logic                  wr_both_accepted;

    //-------------------------------------------------------------------------
    // Read FSM Signals
    //-------------------------------------------------------------------------
    rd_state_t rd_state, rd_next_state;
    logic [DATA_WIDTH-1:0] rd_data_reg;
    logic [1:0]            rd_resp_reg;

    //-------------------------------------------------------------------------
    // Write FSM - Sequential Logic (Process 1)
    //-------------------------------------------------------------------------
    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            wr_state     <= WR_IDLE;
            wr_addr_reg  <= '0;
            ctrl_reg     <= '0;
            o_bvalid     <= 1'b0;
        end else begin
            wr_state <= wr_next_state;

            // Track address acceptance
            if (i_awvalid && o_awready) begin
                wr_addr_reg <= i_awaddr;
            end

            // Write to CTRL_REG when both address and data accepted
            if (wr_both_accepted && (wr_addr_reg == CTRL_REG_ADDR)) begin
                for (int i = 0; i < DATA_WIDTH/8; i++) begin
                    if (i_wstrb[i]) begin
                        ctrl_reg[i*8 +: 8] <= i_wdata[i*8 +: 8];
                    end
                end
            end

            // Generate write response
            if (wr_state == WR_RESP_PENDING) begin
                o_bvalid <= 1'b1;
            end else if (o_bvalid && i_bready) begin
                o_bvalid <= 1'b0;
            end
        end
    end

    //-------------------------------------------------------------------------
    // Write FSM - Next State Logic (Process 2)
    //-------------------------------------------------------------------------
    always_comb begin
        // Default assignments
        wr_next_state = wr_state;
        wr_both_accepted = 1'b0;

        unique case (wr_state)
            WR_IDLE: begin
                if (i_awvalid && i_wvalid) begin
                    // Both AW and W arrive simultaneously
                    wr_next_state = WR_RESP_PENDING;
                    wr_both_accepted = 1'b1;
                end else if (i_awvalid) begin
                    wr_next_state = WR_ADDR_ACCEPTED;
                end else if (i_wvalid) begin
                    wr_next_state = WR_DATA_ACCEPTED;
                end
            end

            WR_ADDR_ACCEPTED: begin
                if (i_wvalid) begin
                    wr_next_state = WR_RESP_PENDING;
                    wr_both_accepted = 1'b1;
                end
            end

            WR_DATA_ACCEPTED: begin
                if (i_awvalid) begin
                    wr_next_state = WR_RESP_PENDING;
                    wr_both_accepted = 1'b1;
                end
            end

            WR_RESP_PENDING: begin
                if (i_bready) begin
                    wr_next_state = WR_IDLE;
                end
            end

            default: begin
                wr_next_state = WR_ERROR;
            end
        endcase
    end

    //-------------------------------------------------------------------------
    // Write FSM - Output Logic (Process 3)
    //-------------------------------------------------------------------------
    always_comb begin
        // Default assignments
        o_awready = 1'b0;
        o_wready  = 1'b0;
        o_bresp   = RESP_OKAY;

        unique case (wr_state)
            WR_IDLE: begin
                o_awready = 1'b1;
                o_wready  = 1'b1;
            end

            WR_ADDR_ACCEPTED: begin
                o_awready = 1'b0;
                o_wready  = 1'b1;
            end

            WR_DATA_ACCEPTED: begin
                o_awready = 1'b1;
                o_wready  = 1'b0;
            end

            WR_RESP_PENDING: begin
                o_awready = 1'b0;
                o_wready  = 1'b0;
                // Set response based on address
                if (wr_addr_reg == CTRL_REG_ADDR) begin
                    o_bresp = RESP_OKAY;
                end else if (wr_addr_reg == STATUS_REG_ADDR) begin
                    o_bresp = RESP_SLVERR;  // Write to read-only register
                end else begin
                    o_bresp = RESP_DECERR;  // Unsupported address
                end
            end

            default: begin
                o_awready = 1'b0;
                o_wready  = 1'b0;
                o_bresp   = RESP_SLVERR;
            end
        endcase
    end

    //-------------------------------------------------------------------------
    // Read FSM - Sequential Logic (Process 1)
    //-------------------------------------------------------------------------
    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            rd_state    <= RD_IDLE;
            rd_data_reg <= '0;
            rd_resp_reg <= RESP_OKAY;
            o_rvalid    <= 1'b0;
        end else begin
            rd_state <= rd_next_state;

            if (i_arvalid && o_arready) begin
                // Combinational read - data available immediately
                unique case (i_araddr)
                    CTRL_REG_ADDR: begin
                        rd_data_reg <= ctrl_reg;
                        rd_resp_reg <= RESP_OKAY;
                    end
                    STATUS_REG_ADDR: begin
                        rd_data_reg <= status_reg;
                        rd_resp_reg <= RESP_OKAY;
                    end
                    default: begin
                        rd_data_reg <= '0;
                        rd_resp_reg <= RESP_DECERR;  // Unsupported address
                    end
                endcase
            end

            if (rd_state == RD_ADDR_ACCEPTED) begin
                o_rvalid <= 1'b1;
            end else if (o_rvalid && i_rready) begin
                o_rvalid <= 1'b0;
            end
        end
    end

    //-------------------------------------------------------------------------
    // Read FSM - Next State Logic (Process 2)
    //-------------------------------------------------------------------------
    always_comb begin
        rd_next_state = rd_state;

        unique case (rd_state)
            RD_IDLE: begin
                if (i_arvalid) begin
                    rd_next_state = RD_ADDR_ACCEPTED;
                end
            end

            RD_ADDR_ACCEPTED: begin
                if (i_rready) begin
                    rd_next_state = RD_IDLE;
                end
            end

            default: begin
                rd_next_state = RD_ERROR;
            end
        endcase
    end

    //-------------------------------------------------------------------------
    // Read FSM - Output Logic (Process 3)
    //-------------------------------------------------------------------------
    always_comb begin
        // Default assignments
        o_arready = 1'b0;
        o_rdata   = rd_data_reg;
        o_rresp   = rd_resp_reg;

        unique case (rd_state)
            RD_IDLE: begin
                o_arready = 1'b1;
            end

            RD_ADDR_ACCEPTED: begin
                o_arready = 1'b0;
            end

            default: begin
                o_arready = 1'b0;
                o_rdata   = '0;
                o_rresp   = RESP_SLVERR;
            end
        endcase
    end

    //-------------------------------------------------------------------------
    // Status Register (Read-only, constant value)
    //-------------------------------------------------------------------------
    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            status_reg <= STATUS_REG_VAL;
        end
    end

    //-------------------------------------------------------------------------
    // SVA Assertions (Protocol & FSM Invariants)
    //-------------------------------------------------------------------------
    // synthesis translate_off

    // VALID must remain asserted until READY (AXI protocol rule)
    always_ff @(posedge i_clk) begin
        if (i_awvalid && !o_awready) begin
            assert (i_awvalid) else $error("AXI4-Lite: AWVALID deasserted before AWREADY");
        end
        if (i_wvalid && !o_wready) begin
            assert (i_wvalid) else $error("AXI4-Lite: WVALID deasserted before WREADY");
        end
        if (i_arvalid && !o_arready) begin
            assert (i_arvalid) else $error("AXI4-Lite: ARVALID deasserted before ARREADY");
        end
        if (o_bvalid && !i_bready) begin
            assert (o_bvalid) else $error("AXI4-Lite: BVALID deasserted before BREADY");
        end
        if (o_rvalid && !i_rready) begin
            assert (o_rvalid) else $error("AXI4-Lite: RVALID deasserted before RREADY");
        end
    end

    // No combinational path from VALID to READY (AXI protocol rule)
    // READY signals are pure combinational functions of state only

    // FSM Legal State Assertions
    always_ff @(posedge i_clk) begin
        assert ((wr_state == WR_IDLE) || (wr_state == WR_ADDR_ACCEPTED) ||
                (wr_state == WR_DATA_ACCEPTED) || (wr_state == WR_RESP_PENDING) ||
                (wr_state == WR_ERROR))
            else $error("AXI4-Lite: Write FSM in illegal state");
        assert ((rd_state == RD_IDLE) || (rd_state == RD_ADDR_ACCEPTED) || (rd_state == RD_ERROR))
            else $error("AXI4-Lite: Read FSM in illegal state");
    end

    // One-hot encoding verification
    always_ff @(posedge i_clk) begin
        assert (($onehot(wr_state)) || (wr_state == WR_ERROR))
            else $error("AXI4-Lite: Write FSM not one-hot");
        assert (($onehot(rd_state)) || (rd_state == RD_ERROR))
            else $error("AXI4-Lite: Read FSM not one-hot");
    end

    // Handshake invariants
    always_ff @(posedge i_clk) begin
        // AWREADY only asserted in IDLE or DATA_ACCEPTED
        assert (!(o_awready && (wr_state == WR_ADDR_ACCEPTED || wr_state == WR_RESP_PENDING || wr_state == WR_ERROR)))
            else $error("AXI4-Lite: AWREADY asserted in invalid state");
        // WREADY only asserted in IDLE or ADDR_ACCEPTED
        assert (!(o_wready && (wr_state == WR_DATA_ACCEPTED || wr_state == WR_RESP_PENDING || wr_state == WR_ERROR)))
            else $error("AXI4-Lite: WREADY asserted in invalid state");
        // BVALID only asserted in RESP_PENDING
        assert (!(o_bvalid && (wr_state != WR_RESP_PENDING)))
            else $error("AXI4-Lite: BVALID asserted in invalid state");
        // ARREADY only asserted in IDLE
        assert (!(o_arready && (rd_state != RD_IDLE)))
            else $error("AXI4-Lite: ARREADY asserted in invalid state");
        // RVALID only asserted in ADDR_ACCEPTED
        assert (!(o_rvalid && (rd_state != RD_ADDR_ACCEPTED)))
            else $error("AXI4-Lite: RVALID asserted in invalid state");
    end

    // synthesis translate_on

endmodule

`default_nettype wire