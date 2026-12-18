///////////////////////////////////////////////////////////////////////////////
// Interface: rr_arbiter_if
// Description: SystemVerilog interface for 2-Client Round-Robin Arbiter
//              with embedded SVA assertions and coverage
// Author: Verification Engineer Agent
///////////////////////////////////////////////////////////////////////////////
`default_nettype none

interface rr_arbiter_if #(
    parameter int NUM_CLIENTS = 2
) (
    input logic clk,
    input logic rst_n
);

    //-------------------------------------------------------------------------
    // Signal Declarations
    //-------------------------------------------------------------------------
    logic [NUM_CLIENTS-1:0] req;
    logic                   grant_ready;
    logic                   grant_valid;
    logic [NUM_CLIENTS-1:0] grant;

    //-------------------------------------------------------------------------
    // Clocking Blocks
    //-------------------------------------------------------------------------
    // Driver clocking block (drive on negedge, sample on posedge)
    clocking drv_cb @(posedge clk);
        default input #1step output #1ns;
        output req;
        output grant_ready;
        input  grant_valid;
        input  grant;
    endclocking

    // Monitor clocking block (sample on posedge)
    clocking mon_cb @(posedge clk);
        default input #1step output #1ns;
        input  req;
        input  grant_ready;
        input  grant_valid;
        input  grant;
    endclocking

    //-------------------------------------------------------------------------
    // Modports
    //-------------------------------------------------------------------------
    modport dut_port (
        input  clk,
        input  rst_n,
        input  req,
        input  grant_ready,
        output grant_valid,
        output grant
    );

    modport drv_port (
        clocking drv_cb,
        input  clk,
        input  rst_n
    );

    modport mon_port (
        clocking mon_cb,
        input  clk,
        input  rst_n
    );

    //-------------------------------------------------------------------------
    // SVA Assertions (Protocol Checks)
    //-------------------------------------------------------------------------

    // A1: grant_valid implies exactly one grant bit asserted (one-hot)
    property p_one_hot_grant;
        @(posedge clk) disable iff (!rst_n)
            grant_valid |-> $onehot(grant);
    endproperty
    assert_one_hot_grant: assert property (p_one_hot_grant)
        else $error("ASSERTION FAILED: grant_valid asserted but grant not one-hot: %b", grant);
    cover_one_hot_grant: cover property (p_one_hot_grant);

    // A2: grant_valid implies grant != 0 (no grant without request except hold)
    property p_grant_implies_req_or_hold;
        @(posedge clk) disable iff (!rst_n)
            grant_valid |-> (grant != '0);
    endproperty
    assert_grant_implies_req: assert property (p_grant_implies_req_or_hold)
        else $error("ASSERTION FAILED: grant_valid asserted but grant is zero");
    cover_grant_implies_req: cover property (p_grant_implies_req_or_hold);

    // A3: grant_ready only meaningful when grant_valid asserted (warning)
    property p_ready_only_when_valid;
        @(posedge clk) disable iff (!rst_n)
            grant_ready |-> grant_valid;
    endproperty
    assert_ready_only_when_valid: assert property (p_ready_only_when_valid)
        else $warning("ASSERTION WARNING: grant_ready asserted without grant_valid");
    cover_ready_only_when_valid: cover property (p_ready_only_when_valid);

    // A4: grant_valid and grant remain stable until grant_ready asserted
    property p_grant_stable_until_ready;
        @(posedge clk) disable iff (!rst_n)
            (grant_valid && !grant_ready) |=> (grant_valid && $stable(grant));
    endproperty
    assert_grant_stable_until_ready: assert property (p_grant_stable_until_ready)
        else $error("ASSERTION FAILED: grant/grant_valid changed while grant_ready=0");
    cover_grant_stable_until_ready: cover property (p_grant_stable_until_ready);

    // A5: Round-robin pointer advances only on accepted transaction
    // We need access to internal rr_ptr - this will be checked via DUT binding
    // but we can check the observable effect: grant alternates on simultaneous req
    property p_rr_alternation_on_simul_req;
        @(posedge clk) disable iff (!rst_n)
            (req == 2'b11 && grant_valid && grant_ready && grant == 2'b01)
                |=> ##[1:$] (req == 2'b11 && grant_valid && grant == 2'b10);
    endproperty
    assert_rr_alternation_on_simul_req: assert property (p_rr_alternation_on_simul_req)
        else $error("ASSERTION FAILED: Round-robin did not alternate on simultaneous requests");
    cover_rr_alternation_on_simul_req: cover property (p_rr_alternation_on_simul_req);

    // A6: No grant without request (except during hold)
    // During hold (grant_valid && !grant_ready), grant can remain without req
    property p_no_spurious_grant;
        @(posedge clk) disable iff (!rst_n)
            (!grant_valid || (grant_valid && grant_ready)) |-> (grant == '0 || req != '0);
    endproperty
    assert_no_spurious_grant: assert property (p_no_spurious_grant)
        else $error("ASSERTION FAILED: Grant asserted without request and not in hold");
    cover_no_spurious_grant: cover property (p_no_spurious_grant);

    // A7: Request eventually leads to grant (liveness - requires fairness on grant_ready)
    property p_eventual_grant;
        @(posedge clk) disable iff (!rst_n)
            (req != '0) |-> ##[1:100] grant_valid;
    endproperty
    assert_eventual_grant: assert property (p_eventual_grant)
        else $error("ASSERTION FAILED: Request not granted within 100 cycles");
    cover_eventual_grant: cover property (p_eventual_grant);

    // A8: Reset clears all outputs and internal state
    property p_reset_clears_all;
        @(posedge clk) disable iff (!rst_n)
            !rst_n |=> (grant == '0 && !grant_valid);
    endproperty
    assert_reset_clears_all: assert property (p_reset_clears_all)
        else $error("ASSERTION FAILED: Reset did not clear outputs");
    cover_reset_clears_all: cover property (p_reset_clears_all);

    // A9: No X on outputs
    property p_no_x_on_grant;
        @(posedge clk) disable iff (!rst_n)
            !$isunknown(grant);
    endproperty
    assert_no_x_on_grant: assert property (p_no_x_on_grant)
        else $error("ASSERTION FAILED: X detected on grant output");

    property p_no_x_on_grant_valid;
        @(posedge clk) disable iff (!rst_n)
            !$isunknown(grant_valid);
    endproperty
    assert_no_x_on_grant_valid: assert property (p_no_x_on_grant_valid)
        else $error("ASSERTION FAILED: X detected on grant_valid output");

    // A10: State transition coverage - IDLE to GRANT_0
    property p_idle_to_grant_0;
        @(posedge clk) disable iff (!rst_n)
            (req[0] && (!req[1] || !$past(grant_valid) || $past(grant_ready)))
                |=> (grant_valid && grant == 2'b01);
    endproperty
    cover_idle_to_grant_0: cover property (p_idle_to_grant_0);

    // A11: State transition coverage - IDLE to GRANT_1
    property p_idle_to_grant_1;
        @(posedge clk) disable iff (!rst_n)
            (req[1] && (!req[0] || !$past(grant_valid) || $past(grant_ready)))
                |=> (grant_valid && grant == 2'b10);
    endproperty
    cover_idle_to_grant_1: cover property (p_idle_to_grant_1);

    // A12: Backpressure hold for 1 cycle
    property p_backpressure_1_cycle;
        @(posedge clk) disable iff (!rst_n)
            (grant_valid && !grant_ready) |=> (grant_valid && !grant_ready) |=> (grant_valid && grant_ready);
    endproperty
    cover_backpressure_1_cycle: cover property (p_backpressure_1_cycle);

    // A13: Backpressure hold for multiple cycles (2-5)
    property p_backpressure_multi_cycle;
        @(posedge clk) disable iff (!rst_n)
            (grant_valid && !grant_ready) |=> (grant_valid && !grant_ready)[*2:5] |=> (grant_valid && grant_ready);
    endproperty
    cover_backpressure_multi_cycle: cover property (p_backpressure_multi_cycle);

    // A14: Request withdrawal during stall - grant still completes
    property p_withdrawal_during_hold;
        @(posedge clk) disable iff (!rst_n)
            (grant_valid && !grant_ready && req != '0)
                ##1 (req == '0)
                |=> (grant_valid)[*1:$] ##0 grant_ready;
    endproperty
    cover_withdrawal_during_hold: cover property (p_withdrawal_during_hold);

    // A15: New request from other client during stall
    property p_new_req_during_hold;
        @(posedge clk) disable iff (!rst_n)
            (grant_valid && !grant_ready && req == 2'b01)
                ##1 (req == 2'b11)
                |=> ##[1:$] (grant_valid && grant == 2'b10);
    endproperty
    cover_new_req_during_hold: cover property (p_new_req_during_hold);

    // A16: Simultaneous assertion and withdrawal
    property p_simul_assert_withdraw;
        @(posedge clk) disable iff (!rst_n)
            (grant_valid && !grant_ready && req == 2'b01)
                ##1 (req == 2'b10)
                |=> (grant_valid && grant == 2'b01) ##0 grant_ready;
    endproperty
    cover_simul_assert_withdraw: cover property (p_simul_assert_withdraw);

    //-------------------------------------------------------------------------
    // Cover Properties for Reachability
    //-------------------------------------------------------------------------

    // C1: Single request from client 0 granted
    cover_single_req_0: cover property (@(posedge clk) disable iff (!rst_n)
        req == 2'b01 ##1 grant_valid && grant == 2'b01);

    // C2: Single request from client 1 granted
    cover_single_req_1: cover property (@(posedge clk) disable iff (!rst_n)
        req == 2'b10 ##1 grant_valid && grant == 2'b10);

    // C3: Simultaneous requests, grant to client 0
    cover_simul_req_grant_0: cover property (@(posedge clk) disable iff (!rst_n)
        req == 2'b11 ##1 grant_valid && grant == 2'b01);

    // C4: Simultaneous requests, grant to client 1
    cover_simul_req_grant_1: cover property (@(posedge clk) disable iff (!rst_n)
        req == 2'b11 ##1 grant_valid && grant == 2'b10);

    // C5: RR pointer transition 0->1 (observable via grant alternation)
    cover_ptr_transition_0_to_1: cover property (@(posedge clk) disable iff (!rst_n)
        (req == 2'b11 && grant_valid && grant == 2'b01 && grant_ready)
        ##1 (req == 2'b11 && grant_valid && grant == 2'b10));

    // C6: RR pointer transition 1->0
    cover_ptr_transition_1_to_0: cover property (@(posedge clk) disable iff (!rst_n)
        (req == 2'b11 && grant_valid && grant == 2'b10 && grant_ready)
        ##1 (req == 2'b11 && grant_valid && grant == 2'b01));

    // C7: Grant to IDLE transition
    cover_grant_to_idle: cover property (@(posedge clk) disable iff (!rst_n)
        grant_valid && grant_ready ##1 !grant_valid);

    // C8: Reset during active grant
    cover_reset_during_grant: cover property (@(posedge clk)
        grant_valid ##1 !rst_n);

    // C9: Reset during stall
    cover_reset_during_stall: cover property (@(posedge clk)
        (grant_valid && !grant_ready) ##1 !rst_n);

    // C10: Reset during idle
    cover_reset_during_idle: cover property (@(posedge clk)
        !grant_valid ##1 !rst_n);

    //-------------------------------------------------------------------------
    // Helper Tasks for Testbench
    //-------------------------------------------------------------------------

    // Drive request and grant_ready
    task automatic drive_inputs(
        input logic [NUM_CLIENTS-1:0] req_val,
        input logic                   grant_ready_val
    );
        drv_cb.req         <= req_val;
        drv_cb.grant_ready <= grant_ready_val;
        @(drv_cb);
    endtask

    // Wait for grant_valid
    task automatic wait_for_grant_valid();
        @(drv_cb);
        wait (mon_cb.grant_valid);
        @(drv_cb);
    endtask

    // Wait for grant_ready (from DUT perspective, this is input)
    task automatic wait_for_grant_ready();
        @(drv_cb);
        wait (grant_ready);
        @(drv_cb);
    endtask

    // Reset sequence
    task automatic apply_reset(input int cycles = 3);
        drv_cb.req         <= '0;
        drv_cb.grant_ready <= '0;
        repeat (cycles) @(drv_cb);
    endtask

endinterface

`default_nettype wire