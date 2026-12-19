//-----------------------------------------------------------------------------
// Module: tb_alu_4bit
// Description: Self-checking testbench for 4-bit ALU
//              Tests all 8 operations with multiple input combinations
//-----------------------------------------------------------------------------

`timescale 1ns / 1ps

module tb_alu_4bit;

    //-------------------------------------------------------------------------
    // Testbench Signals
    //-------------------------------------------------------------------------
    reg  [3:0] A;
    reg  [3:0] B;
    reg  [2:0] opcode;
    wire [3:0] result;
    wire       carry;
    wire       zero;

    //-------------------------------------------------------------------------
    // Test Statistics
    //-------------------------------------------------------------------------
    integer total_tests;
    integer passed_tests;
    integer failed_tests;

    //-------------------------------------------------------------------------
    // Local Parameters - Opcode Definitions (must match DUT)
    //-------------------------------------------------------------------------
    localparam [2:0] OP_ADD = 3'b000;
    localparam [2:0] OP_SUB = 3'b001;
    localparam [2:0] OP_AND = 3'b010;
    localparam [2:0] OP_OR  = 3'b011;
    localparam [2:0] OP_XOR = 3'b100;
    localparam [2:0] OP_NOT = 3'b101;
    localparam [2:0] OP_SHL = 3'b110;
    localparam [2:0] OP_SHR = 3'b111;

    //-------------------------------------------------------------------------
    // Expected Result Variables (for task outputs)
    //-------------------------------------------------------------------------
    reg [3:0] exp_res;
    reg       exp_carry;
    reg       exp_zero;

    //-------------------------------------------------------------------------
    // DUT Instantiation
    //-------------------------------------------------------------------------
    alu_4bit u_dut (
        .i_A     (A),
        .i_B     (B),
        .i_opcode(opcode),
        .o_result(result),
        .o_carry (carry),
        .o_zero  (zero)
    );

    //-------------------------------------------------------------------------
    // Waveform Dumping
    //-------------------------------------------------------------------------
    initial begin
        $dumpfile("../waves/alu_4bit.vcd");
        $dumpvars(0, tb_alu_4bit);
    end

    //-------------------------------------------------------------------------
    // Task: Apply Inputs and Check Results
    //-------------------------------------------------------------------------
    task apply_and_check;
        input [3:0]   exp_result;
        input         exp_carry_in;
        input         exp_zero_in;
        input [100:0] test_name;
        begin
            total_tests = total_tests + 1;
            #1; // Wait for combinational settling

            if ((result === exp_result) && (carry === exp_carry_in) && (zero === exp_zero_in)) begin
                $display("PASS: %s", test_name);
                $display("      A=%b B=%b opcode=%b | result=%b carry=%b zero=%b",
                         A, B, opcode, result, carry, zero);
                passed_tests = passed_tests + 1;
            end else begin
                $display("FAIL: %s", test_name);
                $display("      A=%b B=%b opcode=%b", A, B, opcode);
                $display("      Expected: result=%b carry=%b zero=%b", exp_result, exp_carry_in, exp_zero_in);
                $display("      Got:      result=%b carry=%b zero=%b", result, carry, zero);
                failed_tests = failed_tests + 1;
            end
        end
    endtask

    //-------------------------------------------------------------------------
    // Task: Calculate Expected Results (Reference Model)
    //-------------------------------------------------------------------------
    task calc_expected;
        input [3:0] a_in;
        input [3:0] b_in;
        input [2:0] op_in;
        output [3:0] exp_res_out;
        output       exp_carry_out;
        output       exp_zero_out;
        begin
            case (op_in)
                OP_ADD: begin
                    {exp_carry_out, exp_res_out} = a_in + b_in;
                    exp_zero_out = (exp_res_out == 4'b0000);
                end
                OP_SUB: begin
                    {exp_carry_out, exp_res_out} = a_in - b_in;
                    exp_zero_out = (exp_res_out == 4'b0000);
                end
                OP_AND: begin
                    exp_res_out = a_in & b_in;
                    exp_carry_out = 1'b0;
                    exp_zero_out = (exp_res_out == 4'b0000);
                end
                OP_OR: begin
                    exp_res_out = a_in | b_in;
                    exp_carry_out = 1'b0;
                    exp_zero_out = (exp_res_out == 4'b0000);
                end
                OP_XOR: begin
                    exp_res_out = a_in ^ b_in;
                    exp_carry_out = 1'b0;
                    exp_zero_out = (exp_res_out == 4'b0000);
                end
                OP_NOT: begin
                    exp_res_out = ~a_in;
                    exp_carry_out = 1'b0;
                    exp_zero_out = (exp_res_out == 4'b0000);
                end
                OP_SHL: begin
                    exp_res_out = a_in << 1;
                    exp_carry_out = 1'b0;
                    exp_zero_out = (exp_res_out == 4'b0000);
                end
                OP_SHR: begin
                    exp_res_out = a_in >> 1;
                    exp_carry_out = 1'b0;
                    exp_zero_out = (exp_res_out == 4'b0000);
                end
                default: begin
                    exp_res_out = 4'b0000;
                    exp_carry_out = 1'b0;
                    exp_zero_out = 1'b1;
                end
            endcase
        end
    endtask

    //-------------------------------------------------------------------------
    // Main Test Sequence
    //-------------------------------------------------------------------------
    initial begin
        // Initialize statistics
        total_tests  = 0;
        passed_tests = 0;
        failed_tests = 0;

        $display("============================================");
        $display("Starting ALU 4-bit Self-Checking Testbench");
        $display("============================================\n");

        //---------------------------------------------------------------------
        // Test Group 1: Addition (OP_ADD = 000)
        //---------------------------------------------------------------------
        $display("--- Test Group 1: Addition (opcode=000) ---");
        opcode = OP_ADD;

        // Addition without carry
        A = 4'd3;  B = 4'd5;  calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "ADD: 3 + 5 = 8 (no carry)");

        A = 4'd1;  B = 4'd2;  calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "ADD: 1 + 2 = 3 (no carry)");

        // Addition with carry
        A = 4'd8;  B = 4'd9;  calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "ADD: 8 + 9 = 1 (carry=1)");

        A = 4'd15; B = 4'd1;  calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "ADD: 15 + 1 = 0 (carry=1)");

        A = 4'd7;  B = 4'd9;  calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "ADD: 7 + 9 = 0 (carry=1)");

        // Addition of zero
        A = 4'd0;  B = 4'd5;  calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "ADD: 0 + 5 = 5");

        A = 4'd10; B = 4'd0;  calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "ADD: 10 + 0 = 10");

        //---------------------------------------------------------------------
        // Test Group 2: Subtraction (OP_SUB = 001)
        //---------------------------------------------------------------------
        $display("\n--- Test Group 2: Subtraction (opcode=001) ---");
        opcode = OP_SUB;

        // A > B
        A = 4'd10; B = 4'd3;  calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SUB: 10 - 3 = 7");

        A = 4'd15; B = 4'd5;  calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SUB: 15 - 5 = 10");

        // A = B (zero result)
        A = 4'd7;  B = 4'd7;  calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SUB: 7 - 7 = 0 (zero=1)");

        A = 4'd0;  B = 4'd0;  calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SUB: 0 - 0 = 0 (zero=1)");

        // A < B (underflow, modulo 16)
        A = 4'd3;  B = 4'd10; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SUB: 3 - 10 = 9 (modulo 16)");

        A = 4'd0;  B = 4'd1;  calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SUB: 0 - 1 = 15 (modulo 16)");

        A = 4'd5;  B = 4'd15; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SUB: 5 - 15 = 6 (modulo 16)");

        //---------------------------------------------------------------------
        // Test Group 3: Bitwise AND (OP_AND = 010)
        //---------------------------------------------------------------------
        $display("\n--- Test Group 3: Bitwise AND (opcode=010) ---");
        opcode = OP_AND;

        A = 4'b1010; B = 4'b1100; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "AND: 1010 & 1100 = 1000");

        A = 4'b1111; B = 4'b0000; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "AND: 1111 & 0000 = 0000 (zero=1)");

        A = 4'b0101; B = 4'b1010; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "AND: 0101 & 1010 = 0000 (zero=1)");

        A = 4'b1111; B = 4'b1111; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "AND: 1111 & 1111 = 1111");

        //---------------------------------------------------------------------
        // Test Group 4: Bitwise OR (OP_OR = 011)
        //---------------------------------------------------------------------
        $display("\n--- Test Group 4: Bitwise OR (opcode=011) ---");
        opcode = OP_OR;

        A = 4'b1010; B = 4'b1100; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "OR: 1010 | 1100 = 1110");

        A = 4'b0000; B = 4'b0000; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "OR: 0000 | 0000 = 0000 (zero=1)");

        A = 4'b0101; B = 4'b1010; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "OR: 0101 | 1010 = 1111");

        A = 4'b0001; B = 4'b0010; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "OR: 0001 | 0010 = 0011");

        //---------------------------------------------------------------------
        // Test Group 5: Bitwise XOR (OP_XOR = 100)
        //---------------------------------------------------------------------
        $display("\n--- Test Group 5: Bitwise XOR (opcode=100) ---");
        opcode = OP_XOR;

        A = 4'b1010; B = 4'b1100; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "XOR: 1010 ^ 1100 = 0110");

        A = 4'b1111; B = 4'b1111; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "XOR: 1111 ^ 1111 = 0000 (zero=1)");

        A = 4'b0101; B = 4'b1010; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "XOR: 0101 ^ 1010 = 1111");

        A = 4'b0000; B = 4'b1111; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "XOR: 0000 ^ 1111 = 1111");

        //---------------------------------------------------------------------
        // Test Group 6: Bitwise NOT (OP_NOT = 101)
        //---------------------------------------------------------------------
        $display("\n--- Test Group 6: Bitwise NOT (opcode=101) ---");
        opcode = OP_NOT;

        A = 4'b1010; B = 4'b0000; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "NOT: ~1010 = 0101");

        A = 4'b1111; B = 4'b0000; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "NOT: ~1111 = 0000 (zero=1)");

        A = 4'b0000; B = 4'b0000; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "NOT: ~0000 = 1111");

        A = 4'b0101; B = 4'b0000; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "NOT: ~0101 = 1010");

        // Note: B is ignored for NOT operation

        //---------------------------------------------------------------------
        // Test Group 7: Logical Shift Left (OP_SHL = 110)
        //---------------------------------------------------------------------
        $display("\n--- Test Group 7: Logical Shift Left (opcode=110) ---");
        opcode = OP_SHL;

        A = 4'b0001; B = 4'b0000; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SHL: 0001 << 1 = 0010");

        A = 4'b1000; B = 4'b0000; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SHL: 1000 << 1 = 0000 (zero=1)");

        A = 4'b0101; B = 4'b0000; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SHL: 0101 << 1 = 1010");

        A = 4'b0011; B = 4'b0000; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SHL: 0011 << 1 = 0110");

        // Note: B is ignored for SHL operation

        //---------------------------------------------------------------------
        // Test Group 8: Logical Shift Right (OP_SHR = 111)
        //---------------------------------------------------------------------
        $display("\n--- Test Group 8: Logical Shift Right (opcode=111) ---");
        opcode = OP_SHR;

        A = 4'b1000; B = 4'b0000; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SHR: 1000 >> 1 = 0100");

        A = 4'b0001; B = 4'b0000; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SHR: 0001 >> 1 = 0000 (zero=1)");

        A = 4'b1010; B = 4'b0000; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SHR: 1010 >> 1 = 0501");

        A = 4'b1111; B = 4'b0000; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "SHR: 1111 >> 1 = 0111");

        // Note: B is ignored for SHR operation

        //---------------------------------------------------------------------
        // Test Group 9: Boundary Value Cases
        //---------------------------------------------------------------------
        $display("\n--- Test Group 9: Boundary Value Cases ---");

        // Max values
        A = 4'd15; B = 4'd15; opcode = OP_ADD; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "Boundary: 15 + 15 = 14 (carry=1)");

        A = 4'd15; B = 4'd15; opcode = OP_SUB; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "Boundary: 15 - 15 = 0 (zero=1)");

        A = 4'd15; B = 4'd15; opcode = OP_AND; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "Boundary: 15 & 15 = 15");

        A = 4'd15; B = 4'd15; opcode = OP_OR;  calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "Boundary: 15 | 15 = 15");

        // Min values
        A = 4'd0;  B = 4'd0;  opcode = OP_ADD; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "Boundary: 0 + 0 = 0 (zero=1)");

        A = 4'd0;  B = 4'd0;  opcode = OP_SUB; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "Boundary: 0 - 0 = 0 (zero=1)");

        // Power of 2 boundaries
        A = 4'd8;  B = 4'd8;  opcode = OP_ADD; calc_expected(A, B, opcode, exp_res, exp_carry, exp_zero);
        apply_and_check(exp_res, exp_carry, exp_zero, "Boundary: 8 + 8 = 0 (carry=1)");

        //---------------------------------------------------------------------
        // Test Group 10: Default Case (Invalid Opcode)
        //---------------------------------------------------------------------
        $display("\n--- Test Group 10: Default Case (Invalid Opcode) ---");
        A = 4'd5; B = 4'd3;

        opcode = 3'bxxx; // Unknown
        #1;
        total_tests = total_tests + 1;
        if ((result === 4'b0000) && (carry === 1'b0) && (zero === 1'b1)) begin
            $display("PASS: Default case - outputs safe values");
            passed_tests = passed_tests + 1;
        end else begin
            $display("FAIL: Default case");
            $display("      Got: result=%b carry=%b zero=%b", result, carry, zero);
            failed_tests = failed_tests + 1;
        end

        //---------------------------------------------------------------------
        // Final Summary
        //---------------------------------------------------------------------
        $display("\n============================================");
        $display("TEST SUMMARY");
        $display("============================================");
        $display("Total Tests:  %0d", total_tests);
        $display("Passed:       %0d", passed_tests);
        $display("Failed:       %0d", failed_tests);

        if (failed_tests == 0) begin
            $display("\n*** ALL TESTS PASSED ***");
            $display("Simulation Status: SUCCESS");
        end else begin
            $display("\n*** SOME TESTS FAILED ***");
            $display("Simulation Status: FAILURE");
            $fatal(1, "Testbench failed with %0d errors", failed_tests);
        end
        $display("============================================\n");

        $finish;
    end

endmodule
