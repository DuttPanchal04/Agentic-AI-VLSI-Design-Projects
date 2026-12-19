///////////////////////////////////////////////////////////////////////////////
// Driver: rr_arbiter_driver
// Description: UVM driver for RR Arbiter - drives req and grant_ready
// Author: Verification Engineer Agent
// Updated for UVM 2020-3.2 / Verilator 5.052 compatibility
///////////////////////////////////////////////////////////////////////////////
`default_nettype none

class rr_arbiter_driver extends uvm_driver #(rr_arbiter_seq_item);

    //-------------------------------------------------------------------------
    // Virtual Interface (use base type for Verilator config_db compatibility)
    //-------------------------------------------------------------------------
    virtual rr_arbiter_if vif;

    //-------------------------------------------------------------------------
    // UVM Factory Registration
    //-------------------------------------------------------------------------
    `uvm_component_utils(rr_arbiter_driver)

    //-------------------------------------------------------------------------
    // Constructor
    //-------------------------------------------------------------------------
    function new(string name = "rr_arbiter_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    //-------------------------------------------------------------------------
    // Build Phase - Get Virtual Interface
    //-------------------------------------------------------------------------
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual rr_arbiter_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("BUILD_PHASE", "Virtual interface not found in config_db")
        end
    endfunction

    //-------------------------------------------------------------------------
    // Run Phase - Main Driver Loop
    //-------------------------------------------------------------------------
    virtual task run_phase(uvm_phase phase);
        super.run_phase(phase);
        forever begin
            rr_arbiter_seq_item item;
            seq_item_port.get_next_item(item);
            drive_item(item);
            seq_item_port.item_done();
        end
    endtask

    //-------------------------------------------------------------------------
    // Drive Single Transaction
    //-------------------------------------------------------------------------
    virtual task drive_item(rr_arbiter_seq_item item);
        if (item.is_reset) begin
            drive_reset();
            return;
        end

        // Drive request and grant_ready
        vif.drv_cb.req         <= item.req;
        vif.drv_cb.grant_ready <= item.grant_ready;

        // If stall_cycles > 0, hold grant_ready=0 for that many cycles
        if (item.stall_cycles > 0 && item.grant_ready == 1'b0) begin
            repeat (item.stall_cycles) begin
                @(vif.drv_cb);
                vif.drv_cb.req         <= item.req;
                vif.drv_cb.grant_ready <= 1'b0;
            end
            // Release grant_ready
            @(vif.drv_cb);
            vif.drv_cb.grant_ready <= 1'b1;
        end else begin
            @(vif.drv_cb);
        end
    endtask

    //-------------------------------------------------------------------------
    // Drive Reset Sequence
    //-------------------------------------------------------------------------
    virtual task drive_reset();
        int reset_cycles;
        reset_cycles = $urandom_range(3, 10);

        `uvm_info("DRV_RESET", $sformatf("Driving reset for %0d cycles", reset_cycles), UVM_MEDIUM)

        vif.drv_cb.req         <= '0;
        vif.drv_cb.grant_ready <= '0;

        repeat (reset_cycles) @(vif.drv_cb);

        `uvm_info("DRV_RESET", "Reset released", UVM_MEDIUM)
    endtask

endclass

`default_nettype wire