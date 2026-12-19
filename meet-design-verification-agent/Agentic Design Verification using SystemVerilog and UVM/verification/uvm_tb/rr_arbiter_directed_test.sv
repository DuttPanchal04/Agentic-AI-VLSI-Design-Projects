///////////////////////////////////////////////////////////////////////////////
// Directed Tests: rr_arbiter_directed_test
// Description: Directed test scenarios for RR Arbiter using sequences
// Author: Verification Engineer Agent
// Updated for UVM 2020-3.2 / Verilator 5.052 compatibility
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
        rr_arbiter_single_client_0_seq seq;
        `uvm_info("TEST", "=== Single Client 0 Request Test ===", UVM_LOW)

        seq = rr_arbiter_single_client_0_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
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
        rr_arbiter_single_client_1_seq seq;
        `uvm_info("TEST", "=== Single Client 1 Request Test ===", UVM_LOW)

        seq = rr_arbiter_single_client_1_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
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
        rr_arbiter_simultaneous_req_seq seq;
        `uvm_info("TEST", "=== Simultaneous Requests Fairness Test ===", UVM_LOW)

        seq = rr_arbiter_simultaneous_req_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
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
        rr_arbiter_backpressure_seq seq;
        `uvm_info("TEST", "=== Backpressure Test ===", UVM_LOW)

        seq = rr_arbiter_backpressure_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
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
        rr_arbiter_reset_idle_seq seq;
        `uvm_info("TEST", "=== Reset During Idle Test ===", UVM_LOW)

        seq = rr_arbiter_reset_idle_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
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
        rr_arbiter_reset_grant_seq seq;
        `uvm_info("TEST", "=== Reset During Active Grant Test ===", UVM_LOW)

        seq = rr_arbiter_reset_grant_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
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
        rr_arbiter_reset_stall_seq seq;
        `uvm_info("TEST", "=== Reset During Stall Test ===", UVM_LOW)

        seq = rr_arbiter_reset_stall_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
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
        rr_arbiter_withdrawal_during_stall_seq seq;
        `uvm_info("TEST", "=== Request Withdrawal During Stall Test ===", UVM_LOW)

        seq = rr_arbiter_withdrawal_during_stall_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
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
        rr_arbiter_assert_ungranted_during_stall_seq seq;
        `uvm_info("TEST", "=== Non-Granted Client Asserts During Stall Test ===", UVM_LOW)

        seq = rr_arbiter_assert_ungranted_during_stall_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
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
        rr_arbiter_simul_assert_withdraw_seq seq;
        `uvm_info("TEST", "=== Simultaneous Assertion and Withdrawal Test ===", UVM_LOW)

        seq = rr_arbiter_simul_assert_withdraw_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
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
        rr_arbiter_repeated_cycles_seq seq;
        `uvm_info("TEST", "=== Repeated Arbitration Cycles Test ===", UVM_LOW)

        seq = rr_arbiter_repeated_cycles_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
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
        rr_arbiter_long_backpressure_seq seq;
        `uvm_info("TEST", "=== Long Backpressure Test ===", UVM_LOW)

        seq = rr_arbiter_long_backpressure_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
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
        rr_arbiter_rapid_changes_seq seq;
        `uvm_info("TEST", "=== Rapid Request Changes Test ===", UVM_LOW)

        seq = rr_arbiter_rapid_changes_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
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
        rr_arbiter_grant_ready_toggle_seq seq;
        `uvm_info("TEST", "=== Grant Ready Toggle Test ===", UVM_LOW)

        seq = rr_arbiter_grant_ready_toggle_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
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
        rr_arbiter_idle_seq seq;
        `uvm_info("TEST", "=== Idle Behavior Test ===", UVM_LOW)

        seq = rr_arbiter_idle_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass

`default_nettype wire