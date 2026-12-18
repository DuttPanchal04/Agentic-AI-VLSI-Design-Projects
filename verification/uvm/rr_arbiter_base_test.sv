///////////////////////////////////////////////////////////////////////////////
// Base Test: rr_arbiter_base_test
// Description: Base test class for RR Arbiter - common setup and configuration
// Author: Verification Engineer Agent
///////////////////////////////////////////////////////////////////////////////
`default_nettype none

class rr_arbiter_base_test extends uvm_test;

    //-------------------------------------------------------------------------
    // Environment
    //-------------------------------------------------------------------------
    rr_arbiter_env env;

    //-------------------------------------------------------------------------
    // Virtual Interface
    //-------------------------------------------------------------------------
    virtual rr_arbiter_if.drv_port drv_vif;
    virtual rr_arbiter_if.mon_port mon_vif;

    //-------------------------------------------------------------------------
    // UVM Factory Registration
    //-------------------------------------------------------------------------
    `uvm_component_utils(rr_arbiter_base_test)

    //-------------------------------------------------------------------------
    // Constructor
    //-------------------------------------------------------------------------
    function new(string name = "rr_arbiter_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    //-------------------------------------------------------------------------
    // Build Phase
    //-------------------------------------------------------------------------
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        // Get virtual interfaces from top module
        if (!uvm_config_db #(virtual rr_arbiter_if.drv_port)::get(this, "", "drv_vif", drv_vif)) begin
            `uvm_fatal("BUILD_PHASE", "Driver virtual interface not found in config_db")
        end
        if (!uvm_config_db #(virtual rr_arbiter_if.mon_port)::get(this, "", "mon_vif", mon_vif)) begin
            `uvm_fatal("BUILD_PHASE", "Monitor virtual interface not found in config_db")
        end

        // Pass interfaces to environment
        uvm_config_db #(virtual rr_arbiter_if.drv_port)::set(this, "env.agent", "drv_vif", drv_vif);
        uvm_config_db #(virtual rr_arbiter_if.mon_port)::set(this, "env.agent", "mon_vif", mon_vif);

        // Create environment
        env = rr_arbiter_env::type_id::create("env", this);

        // Set default sequence for sequencer
        uvm_config_db #(uvm_object_wrapper)::set(this, "env.agent.sequencer.run_phase", "default_sequence",
                                                 rr_arbiter_base_sequence::get_type());
    endfunction

    //-------------------------------------------------------------------------
    // End of Elaboration Phase
    //-------------------------------------------------------------------------
    virtual function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        uvm_top.print_topology();
    endfunction

    //-------------------------------------------------------------------------
    // Run Phase - Common Reset Sequence
    //-------------------------------------------------------------------------
    virtual task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this, "Test starting");

        // Apply initial reset
        apply_initial_reset();

        // Run test-specific sequence
        run_test_sequence(phase);

        // Wait for completion
        wait_for_completion();

        phase.drop_objection(this, "Test completed");
    endtask

    //-------------------------------------------------------------------------
    // Apply Initial Reset
    //-------------------------------------------------------------------------
    virtual task apply_initial_reset();
        `uvm_info("BASE_TEST", "Applying initial reset", UVM_LOW)
        drv_vif.drv_cb.req         <= '0;
        drv_vif.drv_cb.grant_ready <= '0;
        repeat (5) @(drv_vif.drv_cb);
        `uvm_info("BASE_TEST", "Initial reset released", UVM_LOW)
    endtask

    //-------------------------------------------------------------------------
    // Run Test Sequence (to be overridden)
    //-------------------------------------------------------------------------
    virtual task run_test_sequence(uvm_phase phase);
        // Override in derived tests
    endtask

    //-------------------------------------------------------------------------
    // Wait for Completion
    //-------------------------------------------------------------------------
    virtual task wait_for_completion();
        // Override in derived tests if needed
        repeat (10) @(drv_vif.drv_cb);
    endtask

endclass

//-------------------------------------------------------------------------
// Base Sequence
//-------------------------------------------------------------------------
class rr_arbiter_base_sequence extends uvm_sequence #(rr_arbiter_seq_item);

    `uvm_object_utils(rr_arbiter_base_sequence)

    function new(string name = "rr_arbiter_base_sequence");
        super.new(name);
    endfunction

    virtual task body();
        // Base sequence does nothing - derived sequences implement stimulus
    endtask

endclass

`default_nettype wire