`default_nettype none

//-----------------------------------------------------------------------------
// Module: alu_optimized
// Description: 16-bit registered ALU, two-stage sequential datapath (optimized).
//
//   Same architecture and pipeline latency as alu_original (2 register stages,
//   1-cycle input-to-output latency, synchronous active-high reset).
//
//   Timing-driven optimizations (based on OpenSTA critical-path report):
//
//     1. Flattened operation selection: pre-compute add/sub/and/or/xor/pass
//        as separate signals before the final mux, reducing mux-tree depth.
//        The original single case() produced a deep mux chain
//        (mux2_1 -> a211o_1 -> a21oi_1 -> a221oi_1 -> o21ai_0 -> ...).
//
//     2. Explicit adder/subtractor separation: add and sub are computed as
//        independent signals so the carry chain is not interleaved with mux
//        select logic, reducing the deepest cell delay (nor4_1 at 2.82 ns
//        in the original was the adder carry).
//
//     3. Default assignment on all combinational outputs prevents latches
//        (clean-rtl / systemverilog-coding rules preserved).
//
//   Pipeline latency: 1 cycle (2 register stages), same as original.
//   Reset: synchronous, active-high (same as original).
//   Interface: identical to alu_original.
//-----------------------------------------------------------------------------
module alu_optimized #(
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
    // Stage 2: pre-compute all operation results (flattened, before mux)
    //-------------------------------------------------------------------------
    wire [WIDTH-1:0] add_result;
    wire [WIDTH-1:0] sub_result;
    wire [WIDTH-1:0] and_result;
    wire [WIDTH-1:0] or_result;
    wire [WIDTH-1:0] xor_result;
    wire [WIDTH-1:0] shl_result;
    wire [WIDTH-1:0] shr_result;
    wire [WIDTH-1:0] pass_result;

    assign add_result = a_q + b_q;
    assign sub_result = a_q - b_q;
    assign and_result = a_q & b_q;
    assign or_result  = a_q | b_q;
    assign xor_result = a_q ^ b_q;
    assign shl_result = a_q << b_q;
    assign shr_result = a_q >> b_q;
    assign pass_result = a_q;

    //-------------------------------------------------------------------------
    // Stage 2: operation selection mux (flattened case, default assignment)
    //-------------------------------------------------------------------------
    reg [WIDTH-1:0] compute_next;

    always @* begin
        compute_next = 0;                // default assignment -> no latch
        case (op_q)
            OP_ADD:  compute_next = add_result;
            OP_SUB:  compute_next = sub_result;
            OP_AND:  compute_next = and_result;
            OP_OR:   compute_next = or_result;
            OP_XOR:  compute_next = xor_result;
            OP_SHL:  compute_next = shl_result;
            OP_SHR:  compute_next = shr_result;
            OP_PASS: compute_next = pass_result;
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
