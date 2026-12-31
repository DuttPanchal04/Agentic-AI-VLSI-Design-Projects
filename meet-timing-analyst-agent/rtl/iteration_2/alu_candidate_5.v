`default_nettype none

//-----------------------------------------------------------------------------
// Module: alu_candidate_5
// Description: 16-bit registered ALU, iteration 5 optimization.
//
// Diagnosis from candidates 1-4:
//   - Reg Q delay ~1.3 ns across all candidates (was 0.32 ns in original) -
//     unable to reduce via RTL restructuring; focusing on logic depth instead
//   - Candidate 3 (best so far): slack -0.40 ns, arrival 4.17 ns, logic 2.86 ns
//   - Critical path has chain of 5 x a311o cells (~1.72 ns) - likely 16-bit
//     ripple carry chain mapped to complex AOI gates
//
// Strategy:
//   1. Carry-select adder: split 16-bit add into two 8-bit halves. Lower 8 bits
//      computed normally; upper 8 bits computed for both carry-in=0 and
//      carry-in=1 in parallel, then muxed based on lower carry-out.
//      Reduces carry path from 16 stages to 8 + 1 mux.
//   2. Same carry-select structure for subtraction (a - b = a + ~b + 1).
//   3. Shifts use b_q[3:0] directly (Yosys barrel shifter).
//   4. Nested case statement (candidate 3 structure) for operation selection.
//   5. Same interface, reset, latency, opcode encoding as original.
//
// Target: arrival <= 3.78 ns for timing closure at 4 ns
//-----------------------------------------------------------------------------
module alu_candidate_5 #(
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
    // Stage 2: carry-select adder (16-bit split into two 8-bit halves)
    //-------------------------------------------------------------------------
    wire [7:0] a_lo = a_q[7:0];
    wire [7:0] b_lo = b_q[7:0];
    wire [7:0] a_hi = a_q[15:8];
    wire [7:0] b_hi = b_q[15:8];

    // Lower 8 bits: normal add (8-bit result, carry-out used for select)
    wire [8:0] add_lo_full = {1'b0, a_lo} + {1'b0, b_lo};
    wire [7:0] add_lo_sum  = add_lo_full[7:0];
    wire       add_lo_cout = add_lo_full[8];

    // Upper 8 bits: carry-select - compute both carry-in options in parallel
    wire [7:0] add_hi_0 = a_hi + b_hi;              // carry-in = 0
    wire [7:0] add_hi_1 = a_hi + b_hi + 8'd1;       // carry-in = 1
    wire [7:0] add_hi_sum = add_lo_cout ? add_hi_1 : add_hi_0;

    wire [WIDTH-1:0] add_result = {add_hi_sum, add_lo_sum};

    // Subtraction: a - b = a + ~b + 1, same carry-select structure
    wire [8:0] sub_lo_full = {1'b0, a_lo} + {1'b0, ~b_lo} + 9'd1;
    wire [7:0] sub_lo_sum  = sub_lo_full[7:0];
    wire       sub_lo_cout = sub_lo_full[8];

    wire [7:0] sub_hi_0 = a_hi + (~b_hi);           // carry-in = 0
    wire [7:0] sub_hi_1 = a_hi + (~b_hi) + 8'd1;     // carry-in = 1
    wire [7:0] sub_hi_sum = sub_lo_cout ? sub_hi_1 : sub_hi_0;

    wire [WIDTH-1:0] sub_result = {sub_hi_sum, sub_lo_sum};

    //-------------------------------------------------------------------------
    // Stage 2: simple bitwise operations
    //-------------------------------------------------------------------------
    wire [WIDTH-1:0] and_result = a_q & b_q;
    wire [WIDTH-1:0] or_result  = a_q | b_q;
    wire [WIDTH-1:0] xor_result = a_q ^ b_q;

    //-------------------------------------------------------------------------
    // Stage 2: nested case - outer selects group by op_q[2:1],
    // inner selects within group by op_q[0]
    //-------------------------------------------------------------------------
    reg [WIDTH-1:0] compute_next;

    always @* begin
        compute_next = 0;
        case (op_q[2:1])
            2'b00: compute_next = op_q[0] ? sub_result : add_result;   // ADD/SUB
            2'b01: compute_next = op_q[0] ? or_result  : and_result;   // AND/OR
            2'b10: compute_next = op_q[0] ? (a_q << b_q[3:0]) : xor_result;  // XOR/SHL
            2'b11: compute_next = op_q[0] ? a_q : (a_q >> b_q[3:0]);  // SHR/PASS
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
