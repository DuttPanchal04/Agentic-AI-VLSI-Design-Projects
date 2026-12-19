//-----------------------------------------------------------------------------
// Module: alu_4bit
// Description: 4-bit combinational Arithmetic Logic Unit (ALU)
//              Implements 8 operations: ADD, SUB, AND, OR, XOR, NOT, SHL, SHR
//-----------------------------------------------------------------------------

`timescale 1ns / 1ps

module alu_4bit (
    input  wire [3:0] i_A,      // Operand A
    input  wire [3:0] i_B,      // Operand B
    input  wire [2:0] i_opcode, // Operation selector
    output reg  [3:0] o_result, // Operation result
    output reg        o_carry,  // Carry flag
    output reg        o_zero    // Zero flag
);

    //-------------------------------------------------------------------------
    // Local Parameters - Opcode Definitions
    //-------------------------------------------------------------------------
    localparam [2:0] OP_ADD = 3'b000;  // A + B
    localparam [2:0] OP_SUB = 3'b001;  // A - B
    localparam [2:0] OP_AND = 3'b010;  // A AND B
    localparam [2:0] OP_OR  = 3'b011;  // A OR B
    localparam [2:0] OP_XOR = 3'b100;  // A XOR B
    localparam [2:0] OP_NOT = 3'b101;  // NOT A
    localparam [2:0] OP_SHL = 3'b110;  // A << 1
    localparam [2:0] OP_SHR = 3'b111;  // A >> 1

    //-------------------------------------------------------------------------
    // Intermediate Signals (reg for procedural assignment)
    //-------------------------------------------------------------------------
    reg [4:0] add_sub_result; // 5-bit for carry
    reg [3:0] logic_result;   // 4-bit for logic ops
    reg [3:0] shift_result;   // 4-bit for shift ops

    //-------------------------------------------------------------------------
    // Combinational Logic
    //-------------------------------------------------------------------------
    always @(*) begin
        // Default assignments to prevent inferred latches
        o_result = 4'b0000;
        o_carry  = 1'b0;
        o_zero   = 1'b0;
        add_sub_result = 5'b0;
        logic_result   = 4'b0;
        shift_result   = 4'b0;

        case (i_opcode)
            //-----------------------------------------------------------------
            // ADD: A + B with carry
            //-----------------------------------------------------------------
            OP_ADD: begin
                add_sub_result = i_A + i_B;
                o_result = add_sub_result[3:0];
                o_carry  = add_sub_result[4];
                o_zero   = (o_result == 4'b0000);
            end

            //-----------------------------------------------------------------
            // SUB: A - B using unsigned arithmetic modulo 16
            //-----------------------------------------------------------------
            OP_SUB: begin
                add_sub_result = i_A - i_B;
                o_result = add_sub_result[3:0];
                o_carry  = add_sub_result[4]; // Borrow (treated as carry)
                o_zero   = (o_result == 4'b0000);
            end

            //-----------------------------------------------------------------
            // AND: Bitwise AND
            //-----------------------------------------------------------------
            OP_AND: begin
                logic_result = i_A & i_B;
                o_result = logic_result;
                o_carry  = 1'b0;
                o_zero   = (o_result == 4'b0000);
            end

            //-----------------------------------------------------------------
            // OR: Bitwise OR
            //-----------------------------------------------------------------
            OP_OR: begin
                logic_result = i_A | i_B;
                o_result = logic_result;
                o_carry  = 1'b0;
                o_zero   = (o_result == 4'b0000);
            end

            //-----------------------------------------------------------------
            // XOR: Bitwise XOR
            //-----------------------------------------------------------------
            OP_XOR: begin
                logic_result = i_A ^ i_B;
                o_result = logic_result;
                o_carry  = 1'b0;
                o_zero   = (o_result == 4'b0000);
            end

            //-----------------------------------------------------------------
            // NOT: Bitwise NOT of A
            //-----------------------------------------------------------------
            OP_NOT: begin
                logic_result = ~i_A;
                o_result = logic_result;
                o_carry  = 1'b0;
                o_zero   = (o_result == 4'b0000);
            end

            //-----------------------------------------------------------------
            // SHL: Logical shift left A by 1
            //-----------------------------------------------------------------
            OP_SHL: begin
                shift_result = i_A << 1;
                o_result = shift_result;
                o_carry  = 1'b0;
                o_zero   = (o_result == 4'b0000);
            end

            //-----------------------------------------------------------------
            // SHR: Logical shift right A by 1
            //-----------------------------------------------------------------
            OP_SHR: begin
                shift_result = i_A >> 1;
                o_result = shift_result;
                o_carry  = 1'b0;
                o_zero   = (o_result == 4'b0000);
            end

            //-----------------------------------------------------------------
            // Default: Safe deterministic outputs
            //-----------------------------------------------------------------
            default: begin
                o_result = 4'b0000;
                o_carry  = 1'b0;
                o_zero   = 1'b1; // Result is zero
            end
        endcase
    end

endmodule
