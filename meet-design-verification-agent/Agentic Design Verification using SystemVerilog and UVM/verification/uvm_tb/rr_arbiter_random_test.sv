///////////////////////////////////////////////////////////////////////////////
// Random Tests: rr_arbiter_random_test
// Description: Randomized test scenarios for RR Arbiter
// Author: Verification Engineer Agent
// Updated for UVM 2020-3.2 / Verilator 5.052 compatibility
///////////////////////////////////////////////////////////////////////////////
`default_nettype none

//------------------------------------------------------------------------------
// Base Random Sequence
//------------------------------------------------------------------------------
class rr_arbiter_random_sequence extends uvm_sequence #(rr_arbiter_seq_item);
    `uvm_object_utils(rr_arbiter_random_sequence)

    rand int num_transactions;

    constraint num_transactions_c {
        num_transactions dist {
            [50:100] := 50,
            [101:500] := 30,
            [501:1000] := 20
        };
    }

    function new(string name = "rr_arbiter_random_sequence");
        super.new(name);
    endfunction

    virtual task body();
        rr_arbiter_seq_item item;
        repeat (num_transactions) begin
            item = rr_arbiter_seq_item::type_id::create("item");
            assert(item.randomize()) else `uvm_fatal("RAND", "Randomization failed")
            start_item(item);
            finish_item(item);
        end
    endtask
endclass

//------------------------------------------------------------------------------
// Stress Random Sequence (Heavy Backpressure)
//------------------------------------------------------------------------------
class rr_arbiter_stress_sequence extends uvm_sequence #(rr_arbiter_seq_item);
    `uvm_object_utils(rr_arbiter_stress_sequence)

    rand int num_transactions;

    constraint num_transactions_c {
        num_transactions dist {
            [100:200] := 50,
            [201:500] := 30,
            [501:1000] := 20
        };
    }

    function new(string name = "rr_arbiter_stress_sequence");
        super.new(name);
    endfunction

    virtual task body();
        rr_arbiter_seq_item item;
        repeat (num_transactions) begin
            item = rr_arbiter_seq_item::type_id::create("item");
            // Override constraints for stress
            assert(item.randomize() with {
                grant_ready dist { 1'b1 := 40, 1'b0 := 60 };
                stall_cycles dist { 0 := 20, [1:5] := 30, [6:20] := 35, [21:50] := 15 };
                req dist { 2'b00 := 5, 2'b01 := 30, 2'b10 := 30, 2'b11 := 35 };
            }) else `uvm_fatal("RAND", "Stress randomization failed")
            start_item(item);
            finish_item(item);
        end
    endtask
endclass

//------------------------------------------------------------------------------
// Fairness-Focused Random Sequence
//------------------------------------------------------------------------------
class rr_arbiter_fairness_sequence extends uvm_sequence #(rr_arbiter_seq_item);
    `uvm_object_utils(rr_arbiter_fairness_sequence)

    rand int num_transactions;

    constraint num_transactions_c {
        num_transactions dist {
            [50:100] := 100
        };
    }

    function new(string name = "rr_arbiter_fairness_sequence");
        super.new(name);
    endfunction

    virtual task body();
        rr_arbiter_seq_item item;
        repeat (num_transactions) begin
            item = rr_arbiter_seq_item::type_id::create("item");
            // Focus on simultaneous requests to test fairness
            assert(item.randomize() with {
                req dist { 2'b11 := 70, 2'b01 := 15, 2'b10 := 15, 2'b00 := 0 };
                grant_ready dist { 1'b1 := 80, 1'b0 := 20 };
            }) else `uvm_fatal("RAND", "Fairness randomization failed")
            start_item(item);
            finish_item(item);
        end
    endtask
endclass

//------------------------------------------------------------------------------
// Reset-Heavy Random Sequence
//------------------------------------------------------------------------------
class rr_arbiter_reset_heavy_sequence extends uvm_sequence #(rr_arbiter_seq_item);
    `uvm_object_utils(rr_arbiter_reset_heavy_sequence)

    rand int num_transactions;

    constraint num_transactions_c {
        num_transactions dist {
            [50:150] := 100
        };
    }

    function new(string name = "rr_arbiter_reset_heavy_sequence");
        super.new(name);
    endfunction

    virtual task body();
        rr_arbiter_seq_item item;
        repeat (num_transactions) begin
            item = rr_arbiter_seq_item::type_id::create("item");
            // More frequent resets
            assert(item.randomize() with {
                is_reset dist { 1'b0 := 90, 1'b1 := 10 };
                grant_ready dist { 1'b1 := 60, 1'b0 := 40 };
            }) else `uvm_fatal("RAND", "Reset-heavy randomization failed")
            start_item(item);
            finish_item(item);
        end
    endtask
endclass

//------------------------------------------------------------------------------
// Long Run Random Sequence (Coverage Closure)
//------------------------------------------------------------------------------
class rr_arbiter_long_run_sequence extends uvm_sequence #(rr_arbiter_seq_item);
    `uvm_object_utils(rr_arbiter_long_run_sequence)

    rand int num_transactions;

    constraint num_transactions_c {
        num_transactions dist {
            [1000:5000] := 100
        };
    }

    function new(string name = "rr_arbiter_long_run_sequence");
        super.new(name);
    endfunction

    virtual task body();
        rr_arbiter_seq_item item;
        repeat (num_transactions) begin
            item = rr_arbiter_seq_item::type_id::create("item");
            assert(item.randomize()) else `uvm_fatal("RAND", "Long-run randomization failed")
            start_item(item);
            finish_item(item);
        end
    endtask
endclass

//------------------------------------------------------------------------------
// Random Test Class
//------------------------------------------------------------------------------
class rr_arbiter_random_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_random_test)

    function new(string name = "rr_arbiter_random_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        rr_arbiter_random_sequence seq;
        `uvm_info("TEST", "=== Random Test ===", UVM_LOW)

        seq = rr_arbiter_random_sequence::type_id::create("random_seq");
        seq.start(env.agent.sequencer);
    endtask

    virtual task wait_for_completion();
        repeat (20) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Stress Test Class
//------------------------------------------------------------------------------
class rr_arbiter_stress_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_stress_test)

    function new(string name = "rr_arbiter_stress_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        rr_arbiter_stress_sequence seq;
        `uvm_info("TEST", "=== Stress Test (Heavy Backpressure) ===", UVM_LOW)

        seq = rr_arbiter_stress_sequence::type_id::create("stress_seq");
        seq.start(env.agent.sequencer);
    endtask

    virtual task wait_for_completion();
        repeat (30) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Fairness Test Class
//------------------------------------------------------------------------------
class rr_arbiter_fairness_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_fairness_test)

    function new(string name = "rr_arbiter_fairness_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        rr_arbiter_fairness_sequence seq;
        `uvm_info("TEST", "=== Fairness Test (Simultaneous Requests) ===", UVM_LOW)

        seq = rr_arbiter_fairness_sequence::type_id::create("fairness_seq");
        seq.start(env.agent.sequencer);
    endtask

    virtual task wait_for_completion();
        repeat (20) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Reset Heavy Test Class
//------------------------------------------------------------------------------
class rr_arbiter_reset_heavy_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_reset_heavy_test)

    function new(string name = "rr_arbiter_reset_heavy_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        rr_arbiter_reset_heavy_sequence seq;
        `uvm_info("TEST", "=== Reset Heavy Test ===", UVM_LOW)

        seq = rr_arbiter_reset_heavy_sequence::type_id::create("reset_heavy_seq");
        seq.start(env.agent.sequencer);
    endtask

    virtual task wait_for_completion();
        repeat (20) @(drv_vif.drv_cb);
    endtask
endclass

//------------------------------------------------------------------------------
// Long Run Test Class
//------------------------------------------------------------------------------
class rr_arbiter_long_run_test extends rr_arbiter_base_test;
    `uvm_component_utils(rr_arbiter_long_run_test)

    function new(string name = "rr_arbiter_long_run_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_test_sequence(uvm_phase phase);
        rr_arbiter_long_run_sequence seq;
        `uvm_info("TEST", "=== Long Run Test (Coverage Closure) ===", UVM_LOW)

        seq = rr_arbiter_long_run_sequence::type_id::create("long_run_seq");
        seq.start(env.agent.sequencer);
    endtask

    virtual task wait_for_completion();
        repeat (50) @(drv_vif.drv_cb);
    endtask
endclass

`default_nettype wire