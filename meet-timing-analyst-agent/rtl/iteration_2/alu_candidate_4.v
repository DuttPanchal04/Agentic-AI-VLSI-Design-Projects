`default_nettype none

//-----------------------------------------------------------------------------
// Module: alu_candidate_4
// Description: 16-bit registered ALU, iteration 4 optimization.
//
// Diagnosis from candidates 1-3:
//   - Reg Q delay ~1.3 ns across all candidates (was 0.32 ns in original)
//     -> RTL structure causes ABC to map registers with high output load
//   - Logic depth 2.86 ns post-register (candidate 3, best so far)
//   - Critical path has chain of 5 x a311o cells (~1.72 ns) - carry/mux chain
//   - Best slack: -0.40 ns (candidate 3), arrival 4.17 ns
//
// Strategy:
//   1. Explicit balanced barrel shifter (4-level tree, b_q[3:0]) - replaces
//      Yosys's default << >> mapping, eliminating deep maj3/a311 chains from shifter
//   2. Case statement for non-shift ops (ADD, SUB, AND, OR, XOR, PASS) -
//      only 2 pre-computed wires (shifts) instead of 8, reducing register fanout
//   3. Same interface, reset, latency, opcode encoding as original
//
// Target: arrival <= 3.78 ns for timing closure at 4 ns
//-----------------------------------------------------------------------------
module alu_candidate_4 #(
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
    // Stage 2: explicit balanced barrel shifter (only for shift operations)
    //-------------------------------------------------------------------------
    wire [3:0] shamt = b_q[3:0];

    // Left shift: logarithmic 4-level mux tree
    wire [WIDTH-1:0] shl_l1 = shamt[0] ? {a_q[14:0], 1'b0}                 : a_q;
    wire [WIDTH-1:0] shl_l2 = shamt[1] ? {shl_l1[13:0], 2'b0}              : shl_l1;
    wire [WIDTH-1:0] shl_l3 = shamt[2] ? {shl_l2[11:0], 4'b0}              : shl_l2;
    wire [WIDTH-1:0] shl_l4 = shamt[3] ? {shl_l3[7:0],  8'b0}              : shl_l3;
    wire [WIDTH-1:0] shl_result = shl_l4;

    // Right shift: same balanced tree structure
    wire [WIDTH-1:0] shr_l1 = shamt[0] ? {1'b0, a_q[15:1]}                 : a_q;
    wire [WIDTH-1:0] shr_l2 = shamt[1] ? {2'b0,  shr_l1[15:2]}             : shr_l1;
    wire [WIDTH-1:0] shr_l3 = shamt[2] ? {4'b0,  shr_l2[15:4]}             : shr_l2;
    wire [WIDTH-1:0] shr_l4 = shamt[3] ? {8'b0,  shr_l3[15:8]}             : shr_l3;
    wire [WIDTH-1:0] shr_result = shr_l4;

    //-------------------------------------------------------------------------
    // Stage 2: case statement for non-shift operations
    // Only shift results are pre-computed; ADD/SUB/AND/OR/XOR/PASS computed
    // inline in the case statement to reduce pre-computed wire fanout.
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
            OP_SHL:  compute_next = shl_result;
            OP_SHR:  compute_next = shr_result;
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
