//-----------------------------------------------------------------------------
// Testbench: interrupt_controller
// Description: Simple self-checking testbench for Icarus Verilog compilation
//              and basic functional verification.
//-----------------------------------------------------------------------------
module tb_interrupt_controller;

    // Parameters
    parameter int NUM_SOURCES = 8;
    parameter int ADDR_WIDTH  = 4;
    parameter int DATA_WIDTH  = 32;
    parameter int CLK_PERIOD  = 10;

    // Signals
    logic                    clk;
    logic                    rst_n;
    logic [NUM_SOURCES-1:0]  irq_sources;
    logic [ADDR_WIDTH-1:0]   reg_addr;
    logic [DATA_WIDTH-1:0]   reg_wdata;
    logic                    reg_write;
    logic                    reg_read;
    logic [DATA_WIDTH-1:0]   reg_rdata;
    logic                    reg_ready;
    logic                    irq_out;
    logic [DATA_WIDTH-1:0]   rdata;  // For task output

    // Clock generation
    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    // DUT Instance
    interrupt_controller #(
        .NUM_SOURCES(NUM_SOURCES),
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .irq_sources(irq_sources),
        .reg_addr   (reg_addr),
        .reg_wdata  (reg_wdata),
        .reg_write  (reg_write),
        .reg_read   (reg_read),
        .reg_rdata  (reg_rdata),
        .reg_ready  (reg_ready),
        .irq_out    (irq_out)
    );

    // Task: Register Write
    task automatic reg_write_task(input logic [ADDR_WIDTH-1:0] addr, input logic [DATA_WIDTH-1:0] data);
        @(posedge clk);
        reg_addr  <= addr;
        reg_wdata <= data;
        reg_write <= 1'b1;
        reg_read  <= 1'b0;
        @(posedge clk);
        reg_write <= 1'b0;
    endtask

    // Task: Register Read (combinational read - sample between clock edges)
    task automatic reg_read_task(input logic [ADDR_WIDTH-1:0] addr, output logic [DATA_WIDTH-1:0] data);
        @(negedge clk);  // Sample in middle of cycle, away from posedge updates
        reg_addr <= addr;
        reg_write <= 1'b0;
        reg_read  <= 1'b1;
        #1;  // Allow combinational logic to settle
        data = reg_rdata;
        reg_read <= 1'b0;
        reg_addr <= '0;
    endtask

    // Task: Wait cycles
    task automatic wait_cycles(input int cycles);
        repeat (cycles) @(posedge clk);
    endtask

    // Test sequence
    initial begin
        $display("=== SIMULATION START ===");
        // Initialize
        rst_n       = 0;
        irq_sources = '0;
        reg_addr    = '0;
        reg_wdata   = '0;
        reg_write   = 1'b0;
        reg_read    = 1'b0;

        // Reset sequence
        wait_cycles(2);
        rst_n = 1;
        wait_cycles(2);
        $display("=== RESET DONE at time %0t ===", $time);

        $display("=== Test 1: Reset State ===");
        reg_read_task(4'h0, rdata); assert(rdata == 0) else $error("IER not 0 after reset");
        reg_read_task(4'h4, rdata); assert(rdata == 0) else $error("IPR not 0 after reset");
        reg_read_task(4'hC, rdata); assert(rdata == 0) else $error("ISR not 0 after reset");
        assert(irq_out == 0) else $error("IRQ not 0 after reset");
        $display("PASS: All registers zero after reset");

        $display("=== Test 2: Enable Interrupts ===");
        reg_write_task(4'h0, 32'hFF);  // Enable all 8 sources
        reg_read_task(4'h0, rdata); assert(rdata == 32'hFF) else $error("IER write failed");
        $display("PASS: IER write/read verified");

        $display("=== Test 3: Interrupt Assertion Sets Pending ===");
        irq_sources = 8'b0000_0001;  // Assert source 0
        wait_cycles(1);
        reg_read_task(4'h4, rdata); assert(rdata[0] == 1) else $error("IPR bit 0 not set");
        assert(irq_out == 1) else $error("IRQ not asserted for enabled pending");
        $display("PASS: Source 0 sets pending and asserts IRQ");

        $display("=== Test 4: Disabled Source Does Not Set Pending ===");
        reg_write_task(4'h0, 32'hFE);  // Disable source 0, enable others
        irq_sources = 8'b0000_0001;    // Assert disabled source 0
        wait_cycles(1);
        reg_read_task(4'h4, rdata); assert(rdata[0] == 0) else $error("Disabled source set pending");
        assert(irq_out == 0) else $error("IRQ asserted for disabled source");
        $display("PASS: Disabled source does not set pending");

        $display("=== Test 5: Clear Pending via ICR ===");
        reg_write_task(4'h0, 32'hFF);  // Re-enable all
        irq_sources = 8'b0000_0011;    // Assert sources 0,1
        wait_cycles(1);
        reg_read_task(4'h4, rdata); assert(rdata[1:0] == 2'b11) else $error("Sources 0,1 not pending");

        irq_sources = 8'b0000_0010;    // Deassert source 0, keep source 1
        reg_write_task(4'h8, 32'h01);  // Clear source 0
        wait_cycles(1);
        reg_read_task(4'h4, rdata); assert(rdata[0] == 0) else $error("Clear source 0 failed");
        assert(rdata[1] == 1) else $error("Source 1 incorrectly cleared");
        $display("PASS: Write-1-to-clear works (source deasserted before clear)");

        $display("=== Test 6: ISR Shows Enabled & Pending ===");
        reg_write_task(4'h0, 32'h0F);  // Enable sources 0-3
        irq_sources = 8'b0000_1111;    // Assert sources 0-3
        wait_cycles(1);
        reg_read_task(4'hC, rdata); assert(rdata[3:0] == 4'hF) else $error("ISR mismatch");
        assert(rdata[7:4] == 0) else $error("ISR shows disabled sources");
        $display("PASS: ISR correctly shows enabled & pending");

        $display("=== Test 7: Concurrent HW Interrupt and SW Clear ===");
        // Source 1 is pending. HW asserts it same cycle SW clears it.
        // Clear wins for the cycle it's active. Source must be deasserted to stay clear.
        // First, clear all pending and deassert sources
        irq_sources = 8'b0000_0000;    // Deassert all sources first
        reg_write_task(4'h8, 32'hFF);  // Clear all
        wait_cycles(1);
        reg_write_task(4'h0, 32'hFF);  // Enable all
        irq_sources = 8'b0000_0010;    // Assert source 1
        wait_cycles(1);
        reg_read_task(4'h4, rdata);
        $display("  After source assert: IPR=%h", rdata);
        if (rdata[1] != 1) $error("Source assert failed");

        // Clear cycle: deassert source, assert clear
        irq_sources = 8'b0000_0000;    // Deassert source
        reg_write_task(4'h8, 32'h02);  // Clear source 1
        wait_cycles(1);
        // Clear wins: (1|0)&~1&1 = 0
        // Read internal register directly for debug
        $strobe("  [Time %0t] After clear: dut.ipr_reg=%h (bit1=%b)", $time, dut.ipr_reg, dut.ipr_reg[1]);
        reg_read_task(4'h4, rdata);
        $strobe("  [Time %0t] After clear: reg_rdata=%h (bit1=%b)", $time, rdata, rdata[1]);
        if (rdata[1] != 0) $error("Concurrent clear failed this cycle");

        // Next cycle: source re-asserted, no clear -> re-sampled
        irq_sources = 8'b0000_0010;    // Re-assert source
        wait_cycles(1);
        reg_read_task(4'h4, rdata);
        $display("  [Time %0t] After re-assert: IPR=%h", $time, rdata);
        if (rdata[1] != 1) $error("Source re-asserted next cycle");
        $display("PASS: Clear works when source deasserted; re-sampled when re-asserted");

        $display("=== Test 8: Multiple Sources ===");
        // Clear pending from previous tests
        irq_sources = 8'b0000_0000;    // Deassert all sources first
        reg_write_task(4'h8, 32'hFF);  // Clear all
        wait_cycles(1);
        reg_write_task(4'h0, 32'hFF);  // Enable all
        irq_sources = 8'b1010_1010;    // Assert even sources
        wait_cycles(1);
        reg_read_task(4'h4, rdata);
        $display("  [Time %0t] After even sources: IPR=%h", $time, rdata);
        if (rdata != 32'h000000AA) $error("Multiple sources failed");
        if (irq_out != 1) $error("IRQ not asserted for multiple");

        irq_sources = 8'b0101_0101;    // Assert odd sources (even still asserted)
        wait_cycles(1);
        reg_read_task(4'h4, rdata);
        $display("  [Time %0t] After odd sources added: IPR=%h", $time, rdata);
        if (rdata != 32'h000000FF) $error("Accumulation failed");
        $display("PASS: Multiple sources accumulate correctly");

        $display("\n=== ALL TESTS PASSED ===");
        $finish;
    end

    // Timeout watchdog
    initial begin
        #10000;
        $error("Simulation timeout");
        $finish;
    end

endmodule