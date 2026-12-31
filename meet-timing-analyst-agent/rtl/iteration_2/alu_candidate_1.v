`default_nettype none

//-----------------------------------------------------------------------------
// Module: alu_candidate_1
// Description: 16-bit registered ALU, iteration 1 optimization.
//
// Diagnosis from previous OpenSTA report:
//   - Reg Q delay increased 0.32 -> 0.94 ns due to high fanout on stage-1
//     registers driving 8 parallel pre-computed operations.
//   - 5 x maj3_1 chain (~1.98 ns) from variable-shift barrel shifter logic.
//   - 12 total logic levels; data arrival 4.84 ns vs required 3.78 ns.
//
// Strategy:
//   1. Explicit balanced barrel shifter (4-level tree controlled by b_q[3:0])
//      instead of relying on Yosys/ABC mapping of << and >> operators.
//   2. Balanced 3-level mux tree for operation selection (8 -> 4 -> 2 -> 1).
//   3. Pre-compute only non-shift operations; shifts use explicit tree.
//
// Interface, reset, latency, opcode encoding: identical to alu_original.
//-----------------------------------------------------------------------------
module alu_candidate_1 #(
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
    // Stage 2: pre-compute simple (non-shift) operations
    //-------------------------------------------------------------------------
    wire [WIDTH-1:0] add_result = a_q + b_q;
    wire [WIDTH-1:0] sub_result = a_q - b_q;
    wire [WIDTH-1:0] and_result = a_q & b_q;
    wire [WIDTH-1:0] or_result  = a_q | b_q;
    wire [WIDTH-1:0] xor_result = a_q ^ b_q;
    wire [WIDTH-1:0] pass_result = a_q;

    //-------------------------------------------------------------------------
    // Stage 2: explicit balanced barrel shifter (4-level tree, b_q[3:0])
    //-------------------------------------------------------------------------
    wire [3:0] shamt = b_q[3:0];

    // Left shift: each level muxes between "shift by 2^k" and "no shift"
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
    // Stage 2: balanced mux tree (8 -> 4 -> 2 -> 1)
    // Level 1: op_q[0] selects within pairs
    // Level 2: op_q[1] selects between pairs
    // Level 3: op_q[2] selects between groups
    //-------------------------------------------------------------------------
    wire [WIDTH-1:0] mux_l1_0 = op_q[0] ? sub_result : add_result;   // ADD/SUB
    wire [WIDTH-1:0] mux_l1_1 = op_q[0] ? or_result  : and_result;   // AND/OR
    wire [WIDTH-1:0] mux_l1_2 = op_q[0] ? shl_result : xor_result;   // XOR/SHL
    wire [WIDTH-1:0] mux_l1_3 = op_q[0] ? pass_result: shr_result;   // SHR/PASS

    wire [WIDTH-1:0] mux_l2_0 = op_q[1] ? mux_l1_1 : mux_l1_0;       // {ADD,SUB} vs {AND,OR}
    wire [WIDTH-1:0] mux_l2_1 = op_q[1] ? mux_l1_3 : mux_l1_2;       // {XOR,SHL} vs {SHR,PASS}

    reg [WIDTH-1:0] compute_next;

    always @* begin
        compute_next = op_q[2] ? mux_l2_1 : mux_l2_0;                // final select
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
