///////////////////////////////////////////////////////////////////////////////
// Base Test: rr_arbiter_base_test
// Description: Base test class for RR Arbiter - common setup and configuration
// Author: Verification Engineer Agent
// Updated for UVM 2020-3.2 / Verilator 5.052 compatibility
///////////////////////////////////////////////////////////////////////////////
`default_nettype none

//-------------------------------------------------------------------------
// Base Sequence
//-------------------------------------------------------------------------
class rr_arbiter_base_sequence extends uvm_sequence #(rr_arbiter_seq_item);

    `uvm_object_utils(rr_arbiter_base_sequence)
    `uvm_declare_p_sequencer(rr_arbiter_sequencer)

    function new(string name = "rr_arbiter_base_sequence");
        super.new(name);
    endfunction

    virtual task body();
        // Base sequence does nothing - derived sequences implement stimulus
    endtask

endclass

//-------------------------------------------------------------------------
// Single Client 0 Request Sequence
//-------------------------------------------------------------------------
class rr_arbiter_single_client_0_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_single_client_0_seq)

    function new(string name = "rr_arbiter_single_client_0_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat (5) begin
            `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })
        end
        // Return to idle
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
    endtask
endclass

//-------------------------------------------------------------------------
// Single Client 1 Request Sequence
//-------------------------------------------------------------------------
class rr_arbiter_single_client_1_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_single_client_1_seq)

    function new(string name = "rr_arbiter_single_client_1_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat (5) begin
            `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })
        end
        // Return to idle
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
    endtask
endclass

//-------------------------------------------------------------------------
// Simultaneous Requests Sequence (Fairness Check)
//-------------------------------------------------------------------------
class rr_arbiter_simultaneous_req_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_simultaneous_req_seq)

    function new(string name = "rr_arbiter_simultaneous_req_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Drive simultaneous requests - should alternate grants
        repeat (10) begin
            `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b1; })
        end
        // Return to idle
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
    endtask
endclass

//-------------------------------------------------------------------------
// Backpressure Sequence (grant_ready = 0)
//-------------------------------------------------------------------------
class rr_arbiter_backpressure_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_backpressure_seq)

    function new(string name = "rr_arbiter_backpressure_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Request with backpressure (stall for 3 cycles)
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b0; stall_cycles == 3; })

        // New request during stall - should be registered but not affect held grant
        `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b0; stall_cycles == 2; })

        // Release backpressure
        `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b1; })

        // Another request with backpressure
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b0; stall_cycles == 5; })
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })

        // Return to idle
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
    endtask
endclass

//-------------------------------------------------------------------------
// Reset During Idle Sequence
//-------------------------------------------------------------------------
class rr_arbiter_reset_idle_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_reset_idle_seq)

    function new(string name = "rr_arbiter_reset_idle_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Normal operation
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })

        // Reset during idle
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b0; is_reset == 1'b1; })

        // Normal operation after reset
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })
    endtask
endclass

//-------------------------------------------------------------------------
// Reset During Active Grant Sequence
//-------------------------------------------------------------------------
class rr_arbiter_reset_grant_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_reset_grant_seq)

    function new(string name = "rr_arbiter_reset_grant_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Start grant
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })

        // Reset during grant
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b0; is_reset == 1'b1; })

        // Normal operation after reset
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })
    endtask
endclass

//-------------------------------------------------------------------------
// Reset During Stall Sequence
//-------------------------------------------------------------------------
class rr_arbiter_reset_stall_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_reset_stall_seq)

    function new(string name = "rr_arbiter_reset_stall_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Start grant with backpressure
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b0; stall_cycles == 3; })

        // Reset during stall (after 2 cycles of stall)
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b0; is_reset == 1'b1; })

        // Normal operation after reset
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })
    endtask
endclass

//-------------------------------------------------------------------------
// Request Withdrawal During Stall Sequence
//-------------------------------------------------------------------------
class rr_arbiter_withdrawal_during_stall_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_withdrawal_during_stall_seq)

    function new(string name = "rr_arbiter_withdrawal_during_stall_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Start grant with backpressure
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b0; stall_cycles == 2; })

        // Withdraw request during stall
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b0; stall_cycles == 2; })

        // Release backpressure - grant should still complete
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })

        // New request after stall
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })
    endtask
endclass

//-------------------------------------------------------------------------
// Non-Granted Client Asserts During Stall Sequence
//-------------------------------------------------------------------------
class rr_arbiter_assert_ungranted_during_stall_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_assert_ungranted_during_stall_seq)

    function new(string name = "rr_arbiter_assert_ungranted_during_stall_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Client 0 gets grant with backpressure
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b0; stall_cycles == 2; })

        // Client 1 asserts request during stall
        `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b0; stall_cycles == 2; })

        // Release backpressure - client 0 grant completes
        `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b1; })

        // Next simultaneous request - should grant to client 1 (RR alternation)
        `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b1; })
    endtask
endclass

//-------------------------------------------------------------------------
// Simultaneous Assertion and Withdrawal Sequence
//-------------------------------------------------------------------------
class rr_arbiter_simul_assert_withdraw_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_simul_assert_withdraw_seq)

    function new(string name = "rr_arbiter_simul_assert_withdraw_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Client 0 gets grant with backpressure
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b0; stall_cycles == 2; })

        // Client 0 withdraws, Client 1 asserts simultaneously
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b0; stall_cycles == 2; })

        // Release backpressure - client 0 grant should still complete
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })

        // Next request - client 1
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })
    endtask
endclass

//-------------------------------------------------------------------------
// Repeated Arbitration Cycles Sequence
//-------------------------------------------------------------------------
class rr_arbiter_repeated_cycles_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_repeated_cycles_seq)

    function new(string name = "rr_arbiter_repeated_cycles_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Multiple complete arbitration cycles
        repeat (5) begin
            `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b1; })  // Simul req
            `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })  // Single req 0
            `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b1; })  // Simul req
            `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })  // Single req 1
        end
    endtask
endclass

//-------------------------------------------------------------------------
// Long Backpressure Sequence
//-------------------------------------------------------------------------
class rr_arbiter_long_backpressure_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_long_backpressure_seq)

    function new(string name = "rr_arbiter_long_backpressure_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Very long stall (20 cycles)
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b0; stall_cycles == 20; })

        // Multiple request changes during long stall
        `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b0; stall_cycles == 10; })
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b0; stall_cycles == 5; })
        `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b0; stall_cycles == 5; })

        // Release
        `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b1; })
    endtask
endclass

//-------------------------------------------------------------------------
// Rapid Request Changes Sequence
//-------------------------------------------------------------------------
class rr_arbiter_rapid_changes_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_rapid_changes_seq)

    function new(string name = "rr_arbiter_rapid_changes_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Rapid fire single requests
        repeat (20) begin
            logic [1:0] r;
            r = $urandom_range(0, 3);
            `uvm_do_with(req, { req == r; grant_ready == 1'b1; })
        end
    endtask
endclass

//-------------------------------------------------------------------------
// Grant Ready Toggle Sequence
//-------------------------------------------------------------------------
class rr_arbiter_grant_ready_toggle_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_grant_ready_toggle_seq)

    function new(string name = "rr_arbiter_grant_ready_toggle_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Start grant
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })

        // Toggle grant_ready rapidly
        repeat (5) begin
            `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b0; stall_cycles == 1; })
            `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })
        end
    endtask
endclass

//-------------------------------------------------------------------------
// Idle Behavior Sequence
//-------------------------------------------------------------------------
class rr_arbiter_idle_seq extends rr_arbiter_base_sequence;
    `uvm_object_utils(rr_arbiter_idle_seq)

    function new(string name = "rr_arbiter_idle_seq");
        super.new(name);
    endfunction

    virtual task body();
        // Long idle periods
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
        repeat (20) begin
            `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
        end

        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
        repeat (20) begin
            `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
        end

        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
        repeat (20) begin
            `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
        end
    endtask
endclass

//-------------------------------------------------------------------------
// Base Test Class
//-------------------------------------------------------------------------
class rr_arbiter_base_test extends uvm_test;

    //-------------------------------------------------------------------------
    // Environment
    //-------------------------------------------------------------------------
    rr_arbiter_env env;

    //-------------------------------------------------------------------------
    // Virtual Interface (use base type for Verilator config_db compatibility)
    //-------------------------------------------------------------------------
    virtual rr_arbiter_if drv_vif;
    virtual rr_arbiter_if mon_vif;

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

        // Get virtual interfaces from top module (use base type for Verilator compatibility)
        if (!uvm_config_db #(virtual rr_arbiter_if)::get(this, "", "drv_vif", drv_vif)) begin
            `uvm_fatal("BUILD_PHASE", "Driver virtual interface not found in config_db")
        end
        if (!uvm_config_db #(virtual rr_arbiter_if)::get(this, "", "mon_vif", mon_vif)) begin
            `uvm_fatal("BUILD_PHASE", "Monitor virtual interface not found in config_db")
        end

        // Pass interfaces to environment
        uvm_config_db #(virtual rr_arbiter_if)::set(this, "env.agent", "drv_vif", drv_vif);
        uvm_config_db #(virtual rr_arbiter_if)::set(this, "env.agent", "mon_vif", mon_vif);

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

`default_nettype wire