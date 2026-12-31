`default_nettype none

//-----------------------------------------------------------------------------
// Module: alu_candidate_3
// Description: 16-bit registered ALU, iteration 3 optimization.
//
// Diagnosis from candidates 1 & 2:
//   - Pre-computing all 8 ops as separate wires -> high fanout on a_q/b_q
//     -> reg Q delay 1.27 ns (was 0.32 ns in original)
//   - Candidate 1 (pre-compute all + explicit shifter): arrival 4.30 ns, slack -0.47 ns
//   - Candidate 2 (case statement, no pre-compute): arrival 4.87 ns, slack -1.04 ns
//
// Strategy:
//   1. Pre-compute ONLY shift operations (2 wires) - these created the maj3 chain
//   2. Use nested case statement for remaining ops: outer case on op_q[2:1]
//      selects group, inner ternary on op_q[0] selects within group
//   3. Fewer pre-computed wires (2 vs 8) -> lower fanout on a_q/b_q
//   4. Same interface, reset, latency, opcode encoding as original
//
// Target: reg Q delay < 0.7 ns AND post-register logic < 3.1 ns
//         -> arrival <= 3.78 ns for timing closure at 4 ns
//-----------------------------------------------------------------------------
module alu_candidate_3 #(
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
    // Stage 2: pre-compute ONLY shift operations (these created the maj3 chain)
    //-------------------------------------------------------------------------
    wire [WIDTH-1:0] shl_result = a_q << b_q[3:0];
    wire [WIDTH-1:0] shr_result = a_q >> b_q[3:0];

    //-------------------------------------------------------------------------
    // Stage 2: nested case - outer selects group by op_q[2:1],
    // inner selects within group by op_q[0]
    //-------------------------------------------------------------------------
    reg [WIDTH-1:0] compute_next;

    always @* begin
        compute_next = 0;
        case (op_q[2:1])
            2'b00: compute_next = op_q[0] ? (a_q - b_q) : (a_q + b_q);   // ADD/SUB
            2'b01: compute_next = op_q[0] ? (a_q | b_q) : (a_q & b_q);   // AND/OR
            2'b10: compute_next = op_q[0] ? shl_result : (a_q ^ b_q);    // XOR/SHL
            2'b11: compute_next = op_q[0] ? a_q : shr_result;             // SHR/PASS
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
