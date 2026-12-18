///////////////////////////////////////////////////////////////////////////////
// Directed Tests: rr_arbiter_directed_test
// Description: Directed test scenarios for RR Arbiter
// Author: Verification Engineer Agent
///////////////////////////////////////////////////////////////////////////////
`default_nettype none

//------------------------------------------------------------------------------
// Single Client 0 Request Test
//------------------------------------------------------------------------------
class rr_arbiter_single_client_0_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_single_client_0_test)

    function new(string name = "rr_arbiter_single_client_0_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        rr_arbiter_seq_item item;
        `uvm_info("TEST", "=== Single Client 0 Request Test ===", UVM_LOW)

        // Drive single request from client 0
        item = rr_arbiter_seq_item::type_id::create("item");
        item.req = 2'b01;
        item.grant_ready = 1'b1;
        item.stall_cycles = 0;
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })

        repeat (5) begin
            `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })
        end

        // Return to idle
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
        repeat (3) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Single Client 1 Request Test
//------------------------------------------------------------------------------
class rr_arbiter_single_client_1_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_single_client_1_test)

    function new(string name = "rr_arbiter_single_client_1_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        `uvm_info("TEST", "=== Single Client 1 Request Test ===", UVM_LOW)

        repeat (5) begin
            `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })
        end

        // Return to idle
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
        repeat (3) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Simultaneous Requests Test (Fairness Check)
//------------------------------------------------------------------------------
class rr_arbiter_simultaneous_req_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_simultaneous_req_test)

    function new(string name = "rr_arbiter_simultaneous_req_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        `uvm_info("TEST", "=== Simultaneous Requests Fairness Test ===", UVM_LOW)

        // Drive simultaneous requests - should alternate grants
        repeat (10) begin
            `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b1; })
        end

        // Return to idle
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
        repeat (3) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Backpressure Test (grant_ready = 0)
//------------------------------------------------------------------------------
class rr_arbiter_backpressure_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_backpressure_test)

    function new(string name = "rr_arbiter_backpressure_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        `uvm_info("TEST", "=== Backpressure Test ===", UVM_LOW)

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
        repeat (3) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Reset During Idle Test
//------------------------------------------------------------------------------
class rr_arbiter_reset_idle_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_reset_idle_test)

    function new(string name = "rr_arbiter_reset_idle_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        `uvm_info("TEST", "=== Reset During Idle Test ===", UVM_LOW)

        // Normal operation
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })

        // Reset during idle
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b0; is_reset == 1'b1; })

        // Normal operation after reset
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })

        repeat (3) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Reset During Active Grant Test
//------------------------------------------------------------------------------
class rr_arbiter_reset_grant_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_reset_grant_test)

    function new(string name = "rr_arbiter_reset_grant_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        `uvm_info("TEST", "=== Reset During Active Grant Test ===", UVM_LOW)

        // Start grant
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })

        // Reset during grant
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b0; is_reset == 1'b1; })

        // Normal operation after reset
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })

        repeat (3) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Reset During Stall Test
//------------------------------------------------------------------------------
class rr_arbiter_reset_stall_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_reset_stall_test)

    function new(string name = "rr_arbiter_reset_stall_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        `uvm_info("TEST", "=== Reset During Stall Test ===", UVM_LOW)

        // Start grant with backpressure
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b0; stall_cycles == 3; })

        // Reset during stall (after 2 cycles of stall)
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b0; is_reset == 1'b1; })

        // Normal operation after reset
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })

        repeat (3) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Request Withdrawal During Stall Test
//------------------------------------------------------------------------------
class rr_arbiter_withdrawal_during_stall_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_withdrawal_during_stall_test)

    function new(string name = "rr_arbiter_withdrawal_during_stall_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        `uvm_info("TEST", "=== Request Withdrawal During Stall Test ===", UVM_LOW)

        // Start grant with backpressure
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b0; stall_cycles == 2; })

        // Withdraw request during stall
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b0; stall_cycles == 2; })

        // Release backpressure - grant should still complete
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })

        // New request after stall
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })

        repeat (3) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Non-Granted Client Asserts During Stall Test
//------------------------------------------------------------------------------
class rr_arbiter_assert_ungranted_during_stall_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_assert_ungranted_during_stall_test)

    function new(string name = "rr_arbiter_assert_ungranted_during_stall_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        `uvm_info("TEST", "=== Non-Granted Client Asserts During Stall Test ===", UVM_LOW)

        // Client 0 gets grant with backpressure
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b0; stall_cycles == 2; })

        // Client 1 asserts request during stall
        `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b0; stall_cycles == 2; })

        // Release backpressure - client 0 grant completes
        `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b1; })

        // Next simultaneous request - should grant to client 1 (RR alternation)
        `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b1; })

        repeat (3) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Simultaneous Assertion and Withdrawal Test
//------------------------------------------------------------------------------
class rr_arbiter_simul_assert_withdraw_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_simul_assert_withdraw_test)

    function new(string name = "rr_arbiter_simul_assert_withdraw_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        `uvm_info("TEST", "=== Simultaneous Assertion and Withdrawal Test ===", UVM_LOW)

        // Client 0 gets grant with backpressure
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b0; stall_cycles == 2; })

        // Client 0 withdraws, Client 1 asserts simultaneously
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b0; stall_cycles == 2; })

        // Release backpressure - client 0 grant should still complete
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })

        // Next request - client 1
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })

        repeat (3) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Repeated Arbitration Cycles Test
//------------------------------------------------------------------------------
class rr_arbiter_repeated_cycles_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_repeated_cycles_test)

    function new(string name = "rr_arbiter_repeated_cycles_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        `uvm_info("TEST", "=== Repeated Arbitration Cycles Test ===", UVM_LOW)

        // Multiple complete arbitration cycles
        repeat (5) begin
            `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b1; })  // Simul req
            `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })  // Single req 0
            `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b1; })  // Simul req
            `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })  // Single req 1
        end

        repeat (3) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Long Backpressure Test
//------------------------------------------------------------------------------
class rr_arbiter_long_backpressure_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_long_backpressure_test)

    function new(string name = "rr_arbiter_long_backpressure_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        `uvm_info("TEST", "=== Long Backpressure Test ===", UVM_LOW)

        // Very long stall (20 cycles)
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b0; stall_cycles == 20; })

        // Multiple request changes during long stall
        `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b0; stall_cycles == 10; })
        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b0; stall_cycles == 5; })
        `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b0; stall_cycles == 5; })

        // Release
        `uvm_do_with(req, { req == 2'b11; grant_ready == 1'b1; })

        repeat (3) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Rapid Request Changes Test
//------------------------------------------------------------------------------
class rr_arbiter_rapid_changes_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_rapid_changes_test)

    function new(string name = "rr_arbiter_rapid_changes_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        `uvm_info("TEST", "=== Rapid Request Changes Test ===", UVM_LOW)

        // Rapid fire single requests
        repeat (20) begin
            logic [1:0] r;
            r = $urandom_range(0, 3);
            `uvm_do_with(req, { req == r; grant_ready == 1'b1; })
        end

        repeat (3) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Grant Ready Toggle Test
//------------------------------------------------------------------------------
class rr_arbiter_grant_ready_toggle_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_grant_ready_toggle_test)

    function new(string name = "rr_arbiter_grant_ready_toggle_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        `uvm_info("TEST", "=== Grant Ready Toggle Test ===", UVM_LOW)

        // Start grant
        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })

        // Toggle grant_ready rapidly
        repeat (5) begin
            `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b0; stall_cycles == 1; })
            `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })
        end

        repeat (3) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Idle Behavior Test
//------------------------------------------------------------------------------
class rr_arbiter_idle_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_idle_test)

    function new(string name = "rr_arbiter_idle_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        `uvm_info("TEST", "=== Idle Behavior Test ===", UVM_LOW)

        // Long idle periods
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
        repeat (20) @(drv_vif.drv_cb);

        `uvm_do_with(req, { req == 2'b01; grant_ready == 1'b1; })
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
        repeat (20) @(drv_vif.drv_cb);

        `uvm_do_with(req, { req == 2'b10; grant_ready == 1'b1; })
        `uvm_do_with(req, { req == 2'b00; grant_ready == 1'b1; })
        repeat (20) @(drv_vif.drv_cb);
    endtask
endclass

`default_nettype wire