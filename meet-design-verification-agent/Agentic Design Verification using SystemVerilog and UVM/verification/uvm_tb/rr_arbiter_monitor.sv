///////////////////////////////////////////////////////////////////////////////
// Monitor: rr_arbiter_monitor
// Description: UVM monitor for RR Arbiter - observes and collects transactions
// Author: Verification Engineer Agent
// Updated for UVM 2020-3.2 / Verilator 5.052 compatibility
///////////////////////////////////////////////////////////////////////////////
`default_nettype none

class rr_arbiter_monitor extends uvm_monitor;

    //-------------------------------------------------------------------------
    // Virtual Interface (use base type for Verilator config_db compatibility)
    //-------------------------------------------------------------------------
    virtual rr_arbiter_if vif;

    //-------------------------------------------------------------------------
    // Analysis Ports
    //-------------------------------------------------------------------------
    uvm_analysis_port #(rr_arbiter_seq_item) ap_item;    // Input transactions
    uvm_analysis_port #(rr_arbiter_seq_item) ap_output;  // Output transactions (for scoreboard)

    //-------------------------------------------------------------------------
    // Internal State
    //-------------------------------------------------------------------------
    rr_arbiter_seq_item last_item;
    bit                 in_grant_phase;
    logic [1:0]         held_grant;
    bit                 held_grant_valid;

    //-------------------------------------------------------------------------
    // UVM Factory Registration
    //-------------------------------------------------------------------------
    `uvm_component_utils(rr_arbiter_monitor)

    //-------------------------------------------------------------------------
    // Constructor
    //-------------------------------------------------------------------------
    function new(string name = "rr_arbiter_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap_item   = new("ap_item", this);
        ap_output = new("ap_output", this);
        in_grant_phase = 1'b0;
        held_grant = 2'b00;
        held_grant_valid = 1'b0;
    endfunction

    //-------------------------------------------------------------------------
    // Build Phase
    //-------------------------------------------------------------------------
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual rr_arbiter_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("BUILD_PHASE", "Virtual interface not found in config_db")
        end
    endfunction

    //-------------------------------------------------------------------------
    // Run Phase
    //-------------------------------------------------------------------------
    virtual task run_phase(uvm_phase phase);
        super.run_phase(phase);
        forever begin
            @(vif.mon_cb);
            collect_transaction();
        end
    endtask

    //-------------------------------------------------------------------------
    // Collect Transaction
    //-------------------------------------------------------------------------
    virtual task collect_transaction();
        rr_arbiter_seq_item item;
        item = rr_arbiter_seq_item::type_id::create("item");

        // Sample inputs
        item.req         = vif.mon_cb.req;
        item.grant_ready = vif.mon_cb.grant_ready;

        // Sample outputs
        item.grant_valid = vif.mon_cb.grant_valid;
        item.grant       = vif.mon_cb.grant;

        // Track grant phase for coverage/debug
        if (item.grant_valid && !in_grant_phase) begin
            in_grant_phase = 1'b1;
            held_grant = item.grant;
            held_grant_valid = 1'b1;
        end else if (in_grant_phase && item.grant_ready) begin
            in_grant_phase = 1'b0;
            held_grant_valid = 1'b0;
        end

        // Send to analysis ports
        ap_item.write(item);
        ap_output.write(item);

        `uvm_info("MON_COLLECT", $sformatf("Collected: %s", item.convert2string()), UVM_HIGH)
    endtask

endclass

`default_nettype wire