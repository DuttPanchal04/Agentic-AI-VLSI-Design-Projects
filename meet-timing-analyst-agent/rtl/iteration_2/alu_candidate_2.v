`default_nettype none

//-----------------------------------------------------------------------------
// Module: alu_candidate_2
// Description: 16-bit registered ALU, iteration 2 optimization.
//
// Diagnosis from candidate 1:
//   - Explicit barrel shifter eliminated maj3 chain (good)
//   - But reg Q delay worsened to 1.27 ns due to high fanout from
//     pre-computing all 8 operations as separate wires driving a_q/b_q
//   - Data arrival 4.30 ns, slack -0.47 ns (still VIOLATED)
//
// Strategy:
//   1. Use case statement (original structure) instead of pre-compute-all
//      wires — Yosys/ABC may map registers with lower drive load.
//   2. Keep explicit b_q[3:0] shift amount for simpler shifter decode.
//   3. Same interface, reset, latency, opcode encoding as original.
//
// Register Q delay target: reduce from 1.27 ns back toward 0.32-0.50 ns.
// Logic depth target: keep under ~3.0 ns post-register.
// Combined target: arrival <= 3.78 ns for timing closure at 4 ns.
//-----------------------------------------------------------------------------
module alu_candidate_2 #(
    parameter WIDTH = 16
) (
    input  wire              clk,
    input  wire              rst,      // synchronous, active-high
    input  wire [WIDTH-1:0]  a,
    input  wire [WIDTH-1:0]  b,
    input  wire [2:0]        op,
    output reg  [WIDTH-1:0]  result
);

    //-------------------------------------------------------------------------
    // Operation encoding
    //-------------------------------------------------------------------------
    parameter [2:0] OP_ADD  = 3'b000;
    parameter [2:0] OP_SUB  = 3'b001;
    parameter [2:0] OP_AND  = 3'b010;
    parameter [2:0] OP_OR   = 3'b011;
    parameter [2:0] OP_XOR  = 3'b100;
    parameter [2:0] OP_SHL  = 3'b101;
    parameter [2:0] OP_SHR  = 3'b110;
    parameter [2:0] OP_PASS = 3'b111;

    //-------------------------------------------------------------------------
    // Stage 1: register the inputs (capture A, B, opcode)
    //-------------------------------------------------------------------------
    reg [WIDTH-1:0] a_q, b_q;
    reg [2:0]       op_q;

    always @(posedge clk) begin
        if (rst) begin
            a_q  <= 0;
            b_q  <= 0;
            op_q <= 0;
        end else begin
            a_q  <= a;
            b_q  <= b;
            op_q <= op;
        end
    end

    //-------------------------------------------------------------------------
    // Stage 2: combinational compute via case statement (no pre-compute wires)
    // Shifts use explicit 4-bit shift amount b_q[3:0] for simpler decode.
    //-------------------------------------------------------------------------
    reg [WIDTH-1:0] compute_next;

    always @* begin
        compute_next = 0;                // default assignment -> no latch
        case (op_q)
            OP_ADD:  compute_next = a_q + b_q;
            OP_SUB:  compute_next = a_q - b_q;
            OP_AND:  compute_next = a_q & b_q;
            OP_OR:   compute_next = a_q | b_q;
            OP_XOR:  compute_next = a_q ^ b_q;
            OP_SHL:  compute_next = a_q << b_q[3:0];
            OP_SHR:  compute_next = a_q >> b_q[3:0];
            OP_PASS: compute_next = a_q;
            default: compute_next = 0;
        endcase
    end

    //-------------------------------------------------------------------------
    // Stage 2 output register
    //-------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            result <= 0;
        end else begin
            result <= compute_next;
        end
    end

endmodule

`default_nettype wire
