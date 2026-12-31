`default_nettype none

//-----------------------------------------------------------------------------
// Module: alu_candidate_7
// Description: 16-bit registered ALU, iteration 7 optimization.
//
// Diagnosis from candidates 1-6:
//   - Candidate 6 (best so far): slack -0.22 ns, arrival 4.00 ns, Q delay 0.92 ns
//     Using full 16-bit b_q for shifts improved Q delay vs b_q[3:0] (1.31 ns)
//   - Critical path: clkinv (0.62) → a221oi (0.44) → o311ai (0.33) → a311o (0.26)
//     → a311oi (0.10) → o311a (0.31) → o311ai (0.35) → a31oi (0.14) → or3 (0.31)
//     → nand3 (0.08) → a31oi (0.06)
//   - Complex AOI cells (o311ai, o311a, a311o) dominate the post-register path
//
// Strategy:
//   1. Same structure as candidate 6 (pre-compute shifts with b_q, nested case)
//   2. Try flat case statement instead of nested - different mux tree structure
//     may produce shorter logic paths through ABC mapping
//   3. Same interface, reset, latency, opcode encoding as original
//
// Target: arrival <= 3.78 ns for timing closure at 4 ns
//-----------------------------------------------------------------------------
module alu_candidate_7 #(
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
    // Stage 2: pre-compute ONLY shift operations
    //-------------------------------------------------------------------------
    wire [WIDTH-1:0] shl_result = a_q << b_q;
    wire [WIDTH-1:0] shr_result = a_q >> b_q;

    //-------------------------------------------------------------------------
    // Stage 2: flat case statement (all 8 ops at one level)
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
