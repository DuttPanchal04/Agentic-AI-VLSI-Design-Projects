///////////////////////////////////////////////////////////////////////////////
// Coverage: rr_arbiter_coverage
// Description: Functional coverage collector for RR Arbiter
// Author: Verification Engineer Agent
// Updated for UVM 2020-3.2 / Verilator 5.052 compatibility
///////////////////////////////////////////////////////////////////////////////
`default_nettype none

class rr_arbiter_coverage extends uvm_subscriber #(rr_arbiter_seq_item);

    //-------------------------------------------------------------------------
    // UVM Factory Registration
    //-------------------------------------------------------------------------
    `uvm_component_utils(rr_arbiter_coverage)

    //-------------------------------------------------------------------------
    // Local Variables for Covergroup Sampling
    //-------------------------------------------------------------------------
    logic [1:0]      cov_req;
    logic            cov_grant_ready;
    logic            cov_grant_valid;
    logic [1:0]      cov_grant;

    //-------------------------------------------------------------------------
    // Covergroups (with formal arguments for sampling from local variables)
    //-------------------------------------------------------------------------

    // Request patterns
    covergroup cg_req_patterns;
        cp_req: coverpoint cov_req {
            bins req_00 = {2'b00};
            bins req_01 = {2'b01};
            bins req_10 = {2'b10};
            bins req_11 = {2'b11};
        }
    endgroup

    // Grant patterns
    covergroup cg_grant_patterns;
        cp_grant: coverpoint cov_grant {
            bins grant_00 = {2'b00};
            bins grant_01 = {2'b01};
            bins grant_10 = {2'b10};
            illegal_bins grant_11 = {2'b11};
        }
    endgroup

    // Grant valid
    covergroup cg_grant_valid;
        cp_grant_valid: coverpoint cov_grant_valid {
            bins gv_0 = {1'b0};
            bins gv_1 = {1'b1};
        }
    endgroup

    // Grant ready
    covergroup cg_grant_ready;
        cp_grant_ready: coverpoint cov_grant_ready {
            bins gr_0 = {1'b0};
            bins gr_1 = {1'b1};
        }
    endgroup

    // Round-robin pointer (sampled when grant_valid && grant_ready)
    covergroup cg_rr_ptr;
        cp_rr_ptr: coverpoint rr_ptr {
            bins ptr_0 = {1'b0};
            bins ptr_1 = {1'b1};
        }
    endgroup

    // State transitions (from reference model perspective)
    `ifndef VERILATOR
    covergroup cg_state_transitions;
        cp_state: coverpoint state {
            bins idle      = {REF_IDLE};
            bins grant_0   = {REF_GRANT_0};
            bins grant_1   = {REF_GRANT_1};
        }
        cp_next_state: coverpoint next_state {
            bins idle      = {REF_IDLE};
            bins grant_0   = {REF_GRANT_0};
            bins grant_1   = {REF_GRANT_1};
        }
        cp_transition: cross cp_state, cp_next_state {
            // Valid transitions
            bins idle_to_grant_0   = binsof(cp_state.idle)      && binsof(cp_next_state.grant_0);
            bins idle_to_grant_1   = binsof(cp_state.idle)      && binsof(cp_next_state.grant_1);
            bins idle_to_idle      = binsof(cp_state.idle)      && binsof(cp_next_state.idle);
            bins grant_0_to_idle   = binsof(cp_state.grant_0)   && binsof(cp_next_state.idle);
            bins grant_0_to_grant_0 = binsof(cp_state.grant_0)  && binsof(cp_next_state.grant_0); // hold
            bins grant_1_to_idle   = binsof(cp_state.grant_1)   && binsof(cp_next_state.idle);
            bins grant_1_to_grant_1 = binsof(cp_state.grant_1)  && binsof(cp_next_state.grant_1); // hold
            // Invalid transitions (should not occur)
            ignore_bins invalid = default;
        }
    endgroup
    `endif

    // Stall duration
    covergroup cg_stall_duration;
        cp_stall_cycles: coverpoint stall_cycles {
            bins stall_0       = {0};
            bins stall_1       = {1};
            bins stall_2_5     = {[2:5]};
            bins stall_6_10    = {[6:10]};
            bins stall_11_20   = {[11:20]};
            bins stall_gt_20   = {[21:$]};
        }
    endgroup

    // Request changes during stall
    covergroup cg_req_during_stall;
        cp_req_change: coverpoint req_change_during_stall {
            bins none            = {0};
            bins withdraw_granted = {1};  // Granted client withdraws
            bins assert_ungranted = {2};  // Non-granted client asserts
            bins both_change      = {3};  // Both change
        }
    endgroup

    // Reset timing
    covergroup cg_reset_timing;
        cp_reset_during: coverpoint reset_during {
            bins reset_idle  = {0};
            bins reset_grant = {1};
            bins reset_stall = {2};
        }
    endgroup

    // Key cross coverages
    covergroup cg_req_grant_cross;
        cp_req: coverpoint cov_req {
            bins req_00 = {2'b00};
            bins req_01 = {2'b01};
            bins req_10 = {2'b10};
            bins req_11 = {2'b11};
        }
        cp_grant_valid: coverpoint cov_grant_valid {
            bins gv_0 = {1'b0};
            bins gv_1 = {1'b1};
        }
        cross cp_req, cp_grant_valid;
    endgroup

    covergroup cg_rr_fairness_cross;
        cp_rr_ptr: coverpoint rr_ptr {
            bins ptr_0 = {1'b0};
            bins ptr_1 = {1'b1};
        }
        cp_simul_req: coverpoint simul_req {
            bins simul = {1};
            bins not_simul = {0};
        }
        cp_grant: coverpoint cov_grant {
            bins grant_01 = {2'b01};
            bins grant_10 = {2'b10};
        }
        `ifndef VERILATOR
        cross cp_rr_ptr, cp_simul_req, cp_grant {
            // Fairness: ptr=0 & simul_req -> grant_01, ptr=1 & simul_req -> grant_10
            bins fair_0 = binsof(cp_rr_ptr.ptr_0) && binsof(cp_simul_req.simul) && binsof(cp_grant.grant_01);
            bins fair_1 = binsof(cp_rr_ptr.ptr_1) && binsof(cp_simul_req.simul) && binsof(cp_grant.grant_10);
        }
        `endif
    endgroup

    covergroup cg_stall_req_cross;
        cp_stall: coverpoint stall_cycles {
            bins stall_0 = {0};
            bins stall_short = {[1:5]};
            bins stall_long = {[6:$]};
        }
        cp_req_change: coverpoint req_change_during_stall {
            bins none = {0};
            bins some_change = {1,2,3};
        }
        cross cp_stall, cp_req_change;
    endgroup

    //-------------------------------------------------------------------------
    // Internal State for Coverage
    //-------------------------------------------------------------------------
    typedef enum logic [1:0] {
        REF_IDLE     = 2'b00,
        REF_GRANT_0  = 2'b01,
        REF_GRANT_1  = 2'b10
    } ref_state_t;

    ref_state_t state, next_state;
    logic       rr_ptr;
    logic       simul_req;
    int         req_change_during_stall;
    int         stall_cycles;
    int         reset_during;
    logic       in_stall;
    int         stall_counter;

    //-------------------------------------------------------------------------
    // Constructor
    //-------------------------------------------------------------------------
    function new(string name = "rr_arbiter_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_req_patterns      = new();
        cg_grant_patterns    = new();
        cg_grant_valid       = new();
        cg_grant_ready       = new();
        cg_rr_ptr            = new();
        `ifndef VERILATOR
        cg_state_transitions = new();
        `endif
        cg_stall_duration    = new();
        cg_req_during_stall  = new();
        cg_reset_timing      = new();
        cg_req_grant_cross   = new();
        `ifndef VERILATOR
        cg_rr_fairness_cross = new();
        `endif
        cg_stall_req_cross   = new();

        state = REF_IDLE;
        next_state = REF_IDLE;
        rr_ptr = 1'b0;
        simul_req = 1'b0;
        req_change_during_stall = 0;
        stall_cycles = 0;
        reset_during = 0;
        in_stall = 1'b0;
        stall_counter = 0;
        cov_req = 2'b00;
        cov_grant_ready = 1'b0;
        cov_grant_valid = 1'b0;
        cov_grant = 2'b00;
    endfunction

    //-------------------------------------------------------------------------
    // Write Method (called via analysis port)
    //-------------------------------------------------------------------------
    virtual function void write(rr_arbiter_seq_item item);
        // Update local variables for covergroup sampling
        cov_req           = item.req;
        cov_grant_ready   = item.grant_ready;
        cov_grant_valid   = item.grant_valid;
        cov_grant         = item.grant;

        // Update internal state tracking
        update_state_tracking(item);

        // Sample covergroups
        sample_covergroups(item);
    endfunction

    //-------------------------------------------------------------------------
    // Update State Tracking
    //-------------------------------------------------------------------------
    virtual function void update_state_tracking(rr_arbiter_seq_item item);
        // Track simultaneous requests
        simul_req = (item.req == 2'b11);

        // Track RR pointer (advances on accepted transaction)
        if (item.grant_valid && item.grant_ready) begin
            rr_ptr = ~rr_ptr;
        end

        // Track state
        state = next_state;
        unique case (state)
            REF_IDLE: begin
                if (item.req[0] && (!item.req[1] || rr_ptr == 1'b0)) begin
                    next_state = REF_GRANT_0;
                end else if (item.req[1] && (!item.req[0] || rr_ptr == 1'b1)) begin
                    next_state = REF_GRANT_1;
                end else begin
                    next_state = REF_IDLE;
                end
            end
            REF_GRANT_0: begin
                if (item.grant_ready) next_state = REF_IDLE;
                else next_state = REF_GRANT_0;
            end
            REF_GRANT_1: begin
                if (item.grant_ready) next_state = REF_IDLE;
                else next_state = REF_GRANT_1;
            end
            default: next_state = REF_IDLE;
        endcase

        // Track stall
        if (item.grant_valid && !item.grant_ready) begin
            if (!in_stall) begin
                in_stall = 1'b1;
                stall_counter = 0;
                req_change_during_stall = 0;
            end else begin
                stall_counter++;
                // Check for request changes during stall
                if (item.req != 2'b00) begin
                    // Simplified: track if any request change during stall
                    req_change_during_stall = 1;
                end
            end
        end else if (in_stall && item.grant_ready) begin
            // Stall ended
            stall_cycles = stall_counter;
            in_stall = 1'b0;
        end

        // Track reset
        if (item.is_reset) begin
            unique case (state)
                REF_IDLE:     reset_during = 0;
                REF_GRANT_0,
                REF_GRANT_1:  reset_during = (in_stall) ? 2 : 1;
                default:      reset_during = 0;
            endcase
        end
    endfunction

    //-------------------------------------------------------------------------
    // Sample Covergroups
    //-------------------------------------------------------------------------
    virtual function void sample_covergroups(rr_arbiter_seq_item item);
        cg_req_patterns.sample();
        cg_grant_patterns.sample();
        cg_grant_valid.sample();
        cg_grant_ready.sample();

        if (item.grant_valid && item.grant_ready) begin
            cg_rr_ptr.sample();
        end

        `ifndef VERILATOR
        cg_state_transitions.sample();
        `endif
        cg_stall_duration.sample();
        cg_req_during_stall.sample();
        cg_reset_timing.sample();
        cg_req_grant_cross.sample();
        `ifndef VERILATOR
        cg_rr_fairness_cross.sample();
        `endif
        cg_stall_req_cross.sample();
    endfunction

    //-------------------------------------------------------------------------
    // Report Phase
    //-------------------------------------------------------------------------
    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("COV_REPORT", "=== Functional Coverage Report ===", UVM_LOW)
        `uvm_info("COV_REPORT", $sformatf("cg_req_patterns:      %0.2f%%", cg_req_patterns.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV_REPORT", $sformatf("cg_grant_patterns:    %0.2f%%", cg_grant_patterns.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV_REPORT", $sformatf("cg_grant_valid:       %0.2f%%", cg_grant_valid.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV_REPORT", $sformatf("cg_grant_ready:       %0.2f%%", cg_grant_ready.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV_REPORT", $sformatf("cg_rr_ptr:            %0.2f%%", cg_rr_ptr.get_inst_coverage()), UVM_LOW)
        `ifndef VERILATOR
        `uvm_info("COV_REPORT", $sformatf("cg_state_transitions: %0.2f%%", cg_state_transitions.get_inst_coverage()), UVM_LOW)
        `endif
        `uvm_info("COV_REPORT", $sformatf("cg_stall_duration:    %0.2f%%", cg_stall_duration.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV_REPORT", $sformatf("cg_req_during_stall:  %0.2f%%", cg_req_during_stall.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV_REPORT", $sformatf("cg_reset_timing:      %0.2f%%", cg_reset_timing.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV_REPORT", $sformatf("cg_req_grant_cross:   %0.2f%%", cg_req_grant_cross.get_inst_coverage()), UVM_LOW)
        `ifndef VERILATOR
        `uvm_info("COV_REPORT", $sformatf("cg_rr_fairness_cross: %0.2f%%", cg_rr_fairness_cross.get_inst_coverage()), UVM_LOW)
        `endif
        `uvm_info("COV_REPORT", $sformatf("cg_stall_req_cross:   %0.2f%%", cg_stall_req_cross.get_inst_coverage()), UVM_LOW)
    endfunction

endclass

`default_nettype wire