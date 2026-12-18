//-----------------------------------------------------------------------------
// Module: rr_arbiter
// Description: 2-Client Round-Robin Request Arbiter with Backpressure Support
//              Implements fair arbitration between two requesters with grant
//              hold capability via grant_ready/grant_valid handshake.
//-----------------------------------------------------------------------------
`default_nettype none

module rr_arbiter #(
    parameter int NUM_CLIENTS = 2
) (
    // Clock and Reset
    input  logic              clk,
    input  logic              rst_n,

    // Control Inputs
    input  logic [NUM_CLIENTS-1:0] req_i,      // Request from clients
    input  logic                     grant_ready_i, // Downstream ready (backpressure)

    // Control Outputs
    output logic                     grant_valid_o, // Grant valid indicator
    output logic [NUM_CLIENTS-1:0]   grant_o      // Grant selection (one-hot)
);

    //-------------------------------------------------------------------------
    // Parameter Validation
    //-------------------------------------------------------------------------
    initial assert (NUM_CLIENTS == 2)
        else $fatal(1, "rr_arbiter: NUM_CLIENTS must be 2 for this implementation");

    //-------------------------------------------------------------------------
    // Local Parameters
    //-------------------------------------------------------------------------
    localparam int GRANT_W = NUM_CLIENTS;

    typedef enum logic [1:0] {
        IDLE      = 2'b00,
        GRANT_0   = 2'b01,
        GRANT_1   = 2'b10
    } state_t;

    localparam logic [GRANT_W-1:0] GRANT_NONE  = '0;
    localparam logic [GRANT_W-1:0] GRANT_C0    = 2'b01;
    localparam logic [GRANT_W-1:0] GRANT_C1    = 2'b10;

    //-------------------------------------------------------------------------
    // Signal Declarations
    //-------------------------------------------------------------------------
    state_t              state_reg, next_state;
    logic                rr_ptr_reg, rr_ptr_next;
    logic [GRANT_W-1:0]  grant_reg, grant_next;
    logic                grant_valid_reg, grant_valid_next;
    logic [GRANT_W-1:0]  req_reg, req_next;

    //-------------------------------------------------------------------------
    // Process 1: Sequential Logic (State & Data Registers)
    //-------------------------------------------------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_reg         <= IDLE;
            rr_ptr_reg        <= 1'b0;      // Client 0 has initial priority
            grant_reg         <= GRANT_NONE;
            grant_valid_reg   <= 1'b0;
            req_reg           <= '0;
        end else begin
            state_reg         <= next_state;
            rr_ptr_reg        <= rr_ptr_next;
            grant_reg         <= grant_next;
            grant_valid_reg   <= grant_valid_next;
            req_reg           <= req_next;
        end
    end

    //-------------------------------------------------------------------------
    // Process 2: Next-State Logic (Combinational)
    //-------------------------------------------------------------------------
    always_comb begin
        // Default assignments (hold current values)
        next_state         = state_reg;
        rr_ptr_next        = rr_ptr_reg;
        grant_next         = grant_reg;
        grant_valid_next   = grant_valid_reg;
        req_next           = req_i;       // Capture requests every cycle

        unique case (state_reg)
            IDLE: begin
                grant_next       = GRANT_NONE;
                grant_valid_next = 1'b0;

                // Arbitration decision based on registered requests and rr_ptr
                if (req_reg[0] && (!req_reg[1] || rr_ptr_reg == 1'b0)) begin
                    next_state         = GRANT_0;
                    grant_next         = GRANT_C0;
                    grant_valid_next   = 1'b1;
                end else if (req_reg[1] && (!req_reg[0] || rr_ptr_reg == 1'b1)) begin
                    next_state         = GRANT_1;
                    grant_next         = GRANT_C1;
                    grant_valid_next   = 1'b1;
                end
                // Else: remain in IDLE with no grant
            end

            GRANT_0: begin
                grant_next       = GRANT_C0;
                grant_valid_next = 1'b1;

                if (grant_ready_i) begin
                    // Transaction accepted: advance round-robin pointer, return to IDLE
                    next_state   = IDLE;
                    rr_ptr_next  = ~rr_ptr_reg;
                end
                // Else: hold grant (remain in GRANT_0), req_next captures new requests
            end

            GRANT_1: begin
                grant_next       = GRANT_C1;
                grant_valid_next = 1'b1;

                if (grant_ready_i) begin
                    // Transaction accepted: advance round-robin pointer, return to IDLE
                    next_state   = IDLE;
                    rr_ptr_next  = ~rr_ptr_reg;
                end
                // Else: hold grant (remain in GRANT_1), req_next captures new requests
            end

            default: begin
                // Illegal state recovery: force to IDLE
                next_state         = IDLE;
                grant_next         = GRANT_NONE;
                grant_valid_next   = 1'b0;
                rr_ptr_next        = 1'b0;
            end
        endcase
    end

    //-------------------------------------------------------------------------
    // Output Assignments
    //-------------------------------------------------------------------------
    assign grant_o       = grant_reg;
    assign grant_valid_o = grant_valid_reg;

    //-------------------------------------------------------------------------
    // Assertions (Synthesis-time excluded)
    //-------------------------------------------------------------------------
    // synthesis translate_off
    // Protocol: grant_valid implies exactly one grant bit asserted
    always_ff @(posedge clk) begin
        if (grant_valid_reg) begin
            assert ($onehot(grant_reg))
                else $error("rr_arbiter: grant_valid asserted but grant not one-hot: %b", grant_reg);
        end
    end

    // Protocol: grant_ready only meaningful when grant_valid asserted
    always_ff @(posedge clk) begin
        if (grant_ready_i && !grant_valid_reg) begin
            $warning("rr_arbiter: grant_ready asserted without grant_valid");
        end
    end

    // Protocol: rr_ptr only toggles on accepted transaction
    always_ff @(posedge clk) begin
        if (grant_valid_reg && grant_ready_i) begin
            assert (rr_ptr_next == ~rr_ptr_reg)
                else $error("rr_arbiter: rr_ptr did not toggle on accepted transaction");
        end
    end

    // No X on outputs
    always_ff @(posedge clk) begin
        assert (!$isunknown(grant_reg))
            else $error("rr_arbiter: X detected on grant output");
        assert (!$isunknown(grant_valid_reg))
            else $error("rr_arbiter: X detected on grant_valid output");
    end

    // State is always legal
    always_ff @(posedge clk) begin
        assert (state_reg == IDLE || state_reg == GRANT_0 || state_reg == GRANT_1)
            else $error("rr_arbiter: Illegal state: %0d", state_reg);
    end
    // synthesis translate_on

endmodule

`default_nettype wire