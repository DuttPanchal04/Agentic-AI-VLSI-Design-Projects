///////////////////////////////////////////////////////////////////////////////
// Top-Level Testbench: rr_arbiter_top
// Description: Top-level UVM testbench for RR Arbiter with Vivado xsim support
// Author: Verification Engineer Agent
///////////////////////////////////////////////////////////////////////////////
`default_nettype none
`timescale 1ns/1ps

module rr_arbiter_top;

    //---------------------------------------------------------------------------
    // Clock and Reset
    //---------------------------------------------------------------------------
    logic clk;
    logic rst_n;

    // Clock generation: 100 MHz (10 ns period)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Reset generation
    initial begin
        rst_n = 1'b0;
        repeat (3) @(posedge clk);
        rst_n = 1'b1;
    end

    //---------------------------------------------------------------------------
    // Interface Instance
    //---------------------------------------------------------------------------
    rr_arbiter_if #(
        .NUM_CLIENTS(2)
    ) vif (
        .clk   (clk),
        .rst_n (rst_n)
    );

    //---------------------------------------------------------------------------
    // DUT Instance
    //---------------------------------------------------------------------------
    rr_arbiter #(
        .NUM_CLIENTS(2)
    ) dut (
        .clk           (clk),
        .rst_n         (rst_n),
        .req_i         (vif.req),
        .grant_ready_i (vif.grant_ready),
        .grant_valid_o (vif.grant_valid),
        .grant_o       (vif.grant)
    );

    //---------------------------------------------------------------------------
    // UVM Test Execution
    //---------------------------------------------------------------------------
    initial begin
        // Set virtual interfaces in config_db
        uvm_config_db #(virtual rr_arbiter_if.drv_port)::set(null, "uvm_test_top.env.agent", "drv_vif", vif);
        uvm_config_db #(virtual rr_arbiter_if.mon_port)::set(null, "uvm_test_top.env.agent", "mon_vif", vif);
        uvm_config_db #(virtual rr_arbiter_if.drv_port)::set(null, "uvm_test_top", "drv_vif", vif);
        uvm_config_db #(virtual rr_arbiter_if.mon_port)::set(null, "uvm_test_top", "mon_vif", vif);

        // Run test (test name passed via +UVM_TESTNAME)
        run_test();
    end

    //---------------------------------------------------------------------------
    // Waveform Dumping (for xsim)
    //---------------------------------------------------------------------------
    initial begin
        $dumpfile("waves.vcd");
        $dumpvars(0, rr_arbiter_top);
        $dumplimit(100000000); // 100MB limit
    end

    //---------------------------------------------------------------------------
    // Simulation Timeout Watchdog
    //---------------------------------------------------------------------------
    initial begin
        #1000000; // 1ms timeout (adjust as needed)
        $display("SIMULATION TIMEOUT - Exiting");
        $finish;
    end

endmodule

`default_nettype wire