`default_nettype none

//-----------------------------------------------------------------------------
// Module: alu_candidate_8
// Description: 16-bit registered ALU, iteration 8 optimization (final).
//
// Diagnosis from candidates 1-7:
//   - Candidate 6 (best so far): slack -0.22 ns, arrival 4.00 ns, Q delay 0.92 ns
//     Nested case on op_q[2:1] then op_q[0] was key improvement
//   - Candidate 7 (flat case): mapped identically to original (-1.36 ns) -
//     confirms nested case structure matters
//   - Need 0.22 ns more for timing closure at 4 ns
//
// Strategy:
//   1. Nested case structure from candidate 6 (op_q[2:1] outer, op_q[0] inner)
//   2. Shifts computed INLINE in case branches (no pre-computed wires) -
//     different mux tree structure may reduce logic depth
//   3. Full 16-bit b_q for shift amount (like candidate 6)
//   4. Same interface, reset, latency, opcode encoding as original
//
// Target: arrival <= 3.78 ns for timing closure at 4 ns
//-----------------------------------------------------------------------------
module alu_candidate_8 #(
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
    // Stage 2: nested case - outer selects group by op_q[2:1],
    // inner selects within group by op_q[0]
    // Shifts computed inline (no pre-computed wires).
    //-------------------------------------------------------------------------
    reg [WIDTH-1:0] compute_next;

    always @* begin
        compute_next = 0;
        case (op_q[2:1])
            2'b00: compute_next = op_q[0] ? (a_q - b_q) : (a_q + b_q);   // ADD/SUB
            2'b01: compute_next = op_q[0] ? (a_q | b_q) : (a_q & b_q);   // AND/OR
            2'b10: compute_next = op_q[0] ? (a_q << b_q) : (a_q ^ b_q);  // XOR/SHL
            2'b11: compute_next = op_q[0] ? a_q : (a_q >> b_q);          // SHR/PASS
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
