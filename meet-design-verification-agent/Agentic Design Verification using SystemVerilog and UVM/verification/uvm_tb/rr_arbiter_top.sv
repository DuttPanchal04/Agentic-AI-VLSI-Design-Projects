///////////////////////////////////////////////////////////////////////////////
// Top-Level Testbench: rr_arbiter_top
// Description: Top-level UVM testbench for RR Arbiter with Verilator 5.052 + UVM 2020-3.2 support
// Author: Verification Engineer Agent
// Updated for UVM 2020-3.2 / Verilator 5.052 compatibility
///////////////////////////////////////////////////////////////////////////////
`default_nettype none
`timescale 1ns/1ps

// Include UVM package and macros
import uvm_pkg::*;
`include "uvm_macros.svh"

// Import UVM components package (compiled separately)
import rr_arbiter_pkg::*;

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
        string uvm_test_name;

        // Set virtual interfaces in config_db (use base type for Verilator compatibility)
        uvm_config_db #(virtual rr_arbiter_if)::set(null, "uvm_test_top.env.agent", "drv_vif", vif);
        uvm_config_db #(virtual rr_arbiter_if)::set(null, "uvm_test_top.env.agent", "mon_vif", vif);
        uvm_config_db #(virtual rr_arbiter_if)::set(null, "uvm_test_top", "drv_vif", vif);
        uvm_config_db #(virtual rr_arbiter_if)::set(null, "uvm_test_top", "mon_vif", vif);

        // Allow UVM_TESTNAME from command line (+UVM_TESTNAME=test_name)
        // run_test() without arguments uses UVM_TESTNAME plusarg
        run_test();
    end

    //---------------------------------------------------------------------------
    // Waveform Dumping (for Verilator - VCD)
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