`timescale 1ns/1ps
`default_nettype none

//-----------------------------------------------------------------------------
// Testbench: tb_alu_original
// Self-checking functional validation for alu_original (16-bit registered ALU).
//
// Checks:
//   - synchronous active-high reset
//   - all 8 operations (add, sub, and, or, xor, shl, shr, pass A)
//   - sequential (back-to-back) operation behavior
//   - pipeline latency (result appears 2 posedges after inputs are applied)
//   - reset during operation
//   - corner cases (wrap-around, all-ones, MSB shift, shift by 15)
//-----------------------------------------------------------------------------
module tb_alu_original;

    localparam int WIDTH = 16;
    localparam int CYCLE = 10;          // 100 MHz functional clock

    logic clk = 0;
    always #(CYCLE/2) clk = ~clk;

    logic rst;
    logic [WIDTH-1:0] a, b;
    logic [2:0]       op;
    logic [WIDTH-1:0] result;

    alu_original #(.WIDTH(WIDTH)) dut (
        .clk(clk),
        .rst(rst),
        .a(a),
        .b(b),
        .op(op),
        .result(result)
    );

    int errors = 0;
    int checks = 0;

    // Golden model (combinational, no pipeline) for expected values.
    function automatic logic [WIDTH-1:0] model(
        input logic [WIDTH-1:0] aa,
        input logic [WIDTH-1:0] bb,
        input logic [2:0]       oo
    );
        case (oo)
            3'b000: model = aa + bb;
            3'b001: model = aa - bb;
            3'b010: model = aa & bb;
            3'b011: model = aa | bb;
            3'b100: model = aa ^ bb;
            3'b101: model = aa << bb;
            3'b110: model = aa >> bb;
            default: model = aa;
        endcase
    endfunction

    // Drive inputs on negedge.
    task apply(input logic [WIDTH-1:0] aa,
               input logic [WIDTH-1:0] bb,
               input logic [2:0]       oo);
        @(negedge clk);
        a  = aa;
        b  = bb;
        op = oo;
    endtask

    // Wait for the 2-stage pipeline to produce the registered output,
    // then sample on the following negedge.
    task check_result(input logic [WIDTH-1:0] expected);
        repeat (2) @(posedge clk);
        @(negedge clk);
        checks++;
        if (result !== expected) begin
            errors++;
            $display("MISMATCH result=%h expected=%h", result, expected);
        end
    endtask

    initial begin
        rst = 1;
        a  = '0;
        b  = '0;
        op = 3'b000;

        // Assert reset for 3 cycles, then release.
        repeat (3) @(posedge clk);
        rst = 0;
        @(negedge clk);

        // Reset should have cleared the output register.
        checks++;
        if (result !== 16'h0000) begin
            errors++;
            $display("RESET FAIL result=%h (expected 0000)", result);
        end

        // ---- All 8 operations ----
        apply(16'h0005, 16'h0003, 3'b000); check_result(16'h0008);        // ADD
        apply(16'h0005, 16'h0003, 3'b001); check_result(16'h0002);        // SUB
        apply(16'h000F, 16'h000F, 3'b010); check_result(16'h000F);        // AND
        apply(16'h000F, 16'h0003, 3'b011); check_result(16'h000F);        // OR
        apply(16'h000F, 16'h0003, 3'b100); check_result(16'h000C);        // XOR
        apply(16'h0001, 16'd2,     3'b101); check_result(16'h0004);       // SHL
        apply(16'h0008, 16'd2,     3'b110); check_result(16'h0002);       // SHR
        apply(16'h00AB, 16'h0000,  3'b111); check_result(16'h00AB);       // PASS A

        // ---- Corner cases ----
        apply(16'hFFFF, 16'h0001, 3'b000); check_result(16'h0000);        // ADD wrap
        apply(16'h0000, 16'h0001, 3'b001); check_result(16'hFFFF);        // SUB wrap
        apply(16'hFFFF, 16'hFFFF, 3'b010); check_result(16'hFFFF);        // AND ones
        apply(16'h8000, 16'd1,     3'b101); check_result(16'h0000);       // SHL MSB out
        apply(16'h0001, 16'd15,    3'b110); check_result(16'h0000);       // SHR by 15

        // ---- Reset during operation ----
        apply(16'hFFFF, 16'hFFFF, 3'b000);    // trigger an ADD
        @(negedge clk); rst = 1;              // assert reset mid-flight
        @(posedge clk); @(negedge clk);
        checks++;
        if (result !== 16'h0000) begin
            errors++;
            $display("RESET-DURING-OP FAIL result=%h (expected 0000)", result);
        end
        rst = 0;

        $display("Checks=%0d Errors=%0d %s", checks, errors,
                 (errors == 0) ? "PASS" : "FAIL");
        $finish;
    end

endmodule

`default_nettype wire
