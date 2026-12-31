`default_nettype none

//-----------------------------------------------------------------------------
// Module: alu_original
// Description: 16-bit registered ALU, two-stage sequential datapath.
//
//   Stage 1 (input register): capture A, B, and opcode into internal regs.
//   Stage 2 (compute + output register): compute the selected operation on
//   the registered operands/opcode and capture the result into the output
//   register.
//
//   Pipeline latency: a value applied at cycle N appears at `result` at
//   cycle N+1 (1-cycle input-to-output latency, traversing 2 register
//   stages: stage-1 capture regs and stage-2 output reg).
//   Reset: synchronous, active-high (per design specification).
//
//   The register-to-register combinational path through the ALU operation
//   logic (a_q / b_q / op_q -> compute_next -> result) is the timing-critical
//   cone analyzed in the STA stage.
//
//   Written in Verilog-2001 for maximum tool compatibility (Yosys 0.9,
//   Icarus Verilog, Verilator). Semantics identical to a SystemVerilog
//   `logic`/`always_ff`/`always_comb` implementation.
//-----------------------------------------------------------------------------
module alu_original #(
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
    // Stage 2: combinational compute on the registered operands/opcode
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
            OP_SHL:  compute_next = a_q << b_q;
            OP_SHR:  compute_next = a_q >> b_q;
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
