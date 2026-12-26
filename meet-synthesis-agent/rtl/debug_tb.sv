module debug_tb;
    parameter int NUM_SOURCES = 8;
    parameter int ADDR_WIDTH = 4;
    parameter int DATA_WIDTH = 32;
    parameter int CLK_PERIOD = 10;

    logic clk, rst_n;
    logic [NUM_SOURCES-1:0] irq_sources;
    logic [ADDR_WIDTH-1:0] reg_addr;
    logic [DATA_WIDTH-1:0] reg_wdata;
    logic reg_write, reg_read;
    logic [DATA_WIDTH-1:0] reg_rdata;
    logic reg_ready, irq_out;

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    interrupt_controller #(.NUM_SOURCES(NUM_SOURCES), .ADDR_WIDTH(ADDR_WIDTH), .DATA_WIDTH(DATA_WIDTH))
    dut (.clk(clk), .rst_n(rst_n), .irq_sources(irq_sources), .reg_addr(reg_addr), .reg_wdata(reg_wdata),
         .reg_write(reg_write), .reg_read(reg_read), .reg_rdata(reg_rdata), .reg_ready(reg_ready), .irq_out(irq_out));

    initial begin
        rst_n = 0; irq_sources = 0; reg_write = 0; reg_read = 0; reg_addr = 0; reg_wdata = 0;
        repeat(2) @(posedge clk);
        rst_n = 1;
        repeat(2) @(posedge clk);

        // Enable all
        @(posedge clk); reg_addr=0; reg_wdata=32'hFF; reg_write=1;
        @(posedge clk); reg_write=0;
        @(posedge clk);

        // Assert source 1
        irq_sources = 2;
        @(posedge clk);
        @(posedge clk);
        $display("Time %0t: After source assert, IPR=%h, irq_out=%b", $time, dut.ipr_reg, irq_out);

        // Clear source 1 (deassert source first)
        irq_sources = 0;
        @(posedge clk); reg_addr=8; reg_wdata=2; reg_write=1;
        @(posedge clk); reg_write=0;
        @(posedge clk);
        $display("Time %0t: After clear, IPR=%h, irq_out=%b", $time, dut.ipr_reg, irq_out);

        // Re-assert source
        irq_sources = 2;
        @(posedge clk);
        @(posedge clk);
        $display("Time %0t: After re-assert, IPR=%h, irq_out=%b", $time, dut.ipr_reg, irq_out);

        $finish;
    end
endmodule
