///////////////////////////////////////////////////////////////////////////////
// Scoreboard: rr_arbiter_scoreboard
// Description: UVM scoreboard for RR Arbiter - checks DUT outputs against reference model
// Author: Verification Engineer Agent
// Updated for UVM 2020-3.2 / Verilator 5.052 compatibility
///////////////////////////////////////////////////////////////////////////////
`default_nettype none

class rr_arbiter_scoreboard extends uvm_scoreboard;

    //-------------------------------------------------------------------------
    // TLM FIFOs for Input/Output Transactions
    //-------------------------------------------------------------------------
    uvm_tlm_analysis_fifo #(rr_arbiter_seq_item) input_fifo;
    uvm_tlm_analysis_fifo #(rr_arbiter_seq_item) output_fifo;

    //-------------------------------------------------------------------------
    // Reference Model State
    //-------------------------------------------------------------------------
    typedef enum logic [1:0] {
        REF_IDLE     = 2'b00,
        REF_GRANT_0  = 2'b01,
        REF_GRANT_1  = 2'b10
    } ref_state_t;

    ref_state_t           ref_state;
    logic                 ref_rr_ptr;          // Round-robin pointer
    logic [1:0]           ref_req_reg;         // Registered requests
    logic [1:0]           ref_grant;           // Expected grant
    logic                 ref_grant_valid;     // Expected grant_valid
    logic                 ref_in_grant_phase;  // In grant hold phase

    //-------------------------------------------------------------------------
    // Statistics
    //-------------------------------------------------------------------------
    int unsigned total_transactions;
    int unsigned passed_transactions;
    int unsigned failed_transactions;
    int unsigned grant_hold_cycles;
    int unsigned rr_ptr_advances;

    //-------------------------------------------------------------------------
    // UVM Factory Registration
    //-------------------------------------------------------------------------
    `uvm_component_utils(rr_arbiter_scoreboard)

    //-------------------------------------------------------------------------
    // Constructor
    //-------------------------------------------------------------------------
    function new(string name = "rr_arbiter_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        input_fifo  = new("input_fifo", this);
        output_fifo = new("output_fifo", this);
    endfunction

    //-------------------------------------------------------------------------
    // Build Phase
    //-------------------------------------------------------------------------
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    endfunction

    //-------------------------------------------------------------------------
    // Run Phase
    //-------------------------------------------------------------------------
    virtual task run_phase(uvm_phase phase);
        super.run_phase(phase);
        fork
            process_inputs();
            process_outputs();
        join
    endtask

    //-------------------------------------------------------------------------
    // Process Input Transactions
    //-------------------------------------------------------------------------
    virtual task process_inputs();
        rr_arbiter_seq_item item;
        forever begin
            input_fifo.get(item);
            update_reference_model(item);
        end
    endtask

    //-------------------------------------------------------------------------
    // Process Output Transactions and Compare
    //-------------------------------------------------------------------------
    virtual task process_outputs();
        rr_arbiter_seq_item exp_item, act_item;
        forever begin
            output_fifo.get(act_item);
            exp_item = create_expected_item(act_item);
            compare_items(exp_item, act_item);
        end
    endtask

    //-------------------------------------------------------------------------
    // Update Reference Model
    //-------------------------------------------------------------------------
    virtual function void update_reference_model(rr_arbiter_seq_item item);
        // Capture requests every cycle (like DUT)
        ref_req_reg = item.req;

        // Process reset
        if (item.is_reset) begin
            reset_reference_model();
            return;
        end

        // Reference model FSM
        unique case (ref_state)
            REF_IDLE: begin
                ref_grant       = 2'b00;
                ref_grant_valid = 1'b0;
                ref_in_grant_phase = 1'b0;

                // Arbitration decision
                if (ref_req_reg[0] && (!ref_req_reg[1] || ref_rr_ptr == 1'b0)) begin
                    ref_state           = REF_GRANT_0;
                    ref_grant           = 2'b01;
                    ref_grant_valid     = 1'b1;
                    ref_in_grant_phase  = 1'b1;
                end else if (ref_req_reg[1] && (!ref_req_reg[0] || ref_rr_ptr == 1'b1)) begin
                    ref_state           = REF_GRANT_1;
                    ref_grant           = 2'b10;
                    ref_grant_valid     = 1'b1;
                    ref_in_grant_phase  = 1'b1;
                end
            end

            REF_GRANT_0: begin
                ref_grant       = 2'b01;
                ref_grant_valid = 1'b1;

                if (item.grant_ready) begin
                    // Transaction accepted
                    ref_state           = REF_IDLE;
                    ref_rr_ptr          = ~ref_rr_ptr;
                    ref_in_grant_phase  = 1'b0;
                    rr_ptr_advances++;
                end
                // Else: hold grant (stay in REF_GRANT_0)
            end

            REF_GRANT_1: begin
                ref_grant       = 2'b10;
                ref_grant_valid = 1'b1;

                if (item.grant_ready) begin
                    // Transaction accepted
                    ref_state           = REF_IDLE;
                    ref_rr_ptr          = ~ref_rr_ptr;
                    ref_in_grant_phase  = 1'b0;
                    rr_ptr_advances++;
                end
                // Else: hold grant (stay in REF_GRANT_1)
            end

            default: begin
                reset_reference_model();
            end
        endcase

        // Track grant hold cycles
        if (ref_in_grant_phase && !item.grant_ready) begin
            grant_hold_cycles++;
        end
    endfunction

    //-------------------------------------------------------------------------
    // Reset Reference Model
    //-------------------------------------------------------------------------
    virtual function void reset_reference_model();
        ref_state           = REF_IDLE;
        ref_rr_ptr          = 1'b0;
        ref_req_reg         = 2'b00;
        ref_grant           = 2'b00;
        ref_grant_valid     = 1'b0;
        ref_in_grant_phase  = 1'b0;
    endfunction

    //-------------------------------------------------------------------------
    // Create Expected Item from Reference Model
    //-------------------------------------------------------------------------
    virtual function rr_arbiter_seq_item create_expected_item(rr_arbiter_seq_item act_item);
        rr_arbiter_seq_item exp_item;
        exp_item = rr_arbiter_seq_item::type_id::create("exp_item");
        exp_item.req         = act_item.req;
        exp_item.grant_ready = act_item.grant_ready;
        exp_item.grant_valid = ref_grant_valid;
        exp_item.grant       = ref_grant;
        exp_item.is_reset    = act_item.is_reset;
        return exp_item;
    endfunction

    //-------------------------------------------------------------------------
    // Compare Expected vs Actual
    //-------------------------------------------------------------------------
    virtual function void compare_items(rr_arbiter_seq_item exp, rr_arbiter_seq_item act);
        bit match = 1'b1;
        string mismatch_details = "";

        total_transactions++;

        // Compare grant_valid
        if (exp.grant_valid !== act.grant_valid) begin
            match = 1'b0;
            mismatch_details = {mismatch_details, $sformatf(" grant_valid: exp=%0b act=%0b;", exp.grant_valid, act.grant_valid)};
        end

        // Compare grant (only when grant_valid)
        if (exp.grant_valid && act.grant_valid) begin
            if (exp.grant !== act.grant) begin
                match = 1'b0;
                mismatch_details = {mismatch_details, $sformatf(" grant: exp=%02b act=%02b;", exp.grant, act.grant)};
            end
        end else if (exp.grant_valid !== act.grant_valid) begin
            // grant_valid mismatch already caught above
        end else if (!exp.grant_valid && !act.grant_valid) begin
            // Both not valid - grant should be 0
            if (act.grant !== 2'b00) begin
                match = 1'b0;
                mismatch_details = {mismatch_details, $sformatf(" grant not zero when invalid: act=%02b;", act.grant)};
            end
        end

        if (match) begin
            passed_transactions++;
            `uvm_info("SCB_PASS", $sformatf("Transaction %0d PASSED: %s", total_transactions, act.convert2string()), UVM_HIGH)
        end else begin
            failed_transactions++;
            `uvm_error("SCB_FAIL", $sformatf("Transaction %0d FAILED: %s | Mismatches: %s", total_transactions, act.convert2string(), mismatch_details))
        end
    endfunction

    //-------------------------------------------------------------------------
    // Report Phase
    //-------------------------------------------------------------------------
    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("SCB_REPORT", $sformatf("=== Scoreboard Summary ==="), UVM_LOW)
        `uvm_info("SCB_REPORT", $sformatf("Total Transactions:  %0d", total_transactions), UVM_LOW)
        `uvm_info("SCB_REPORT", $sformatf("Passed:              %0d", passed_transactions), UVM_LOW)
        `uvm_info("SCB_REPORT", $sformatf("Failed:              %0d", failed_transactions), UVM_LOW)
        `uvm_info("SCB_REPORT", $sformatf("Grant Hold Cycles:   %0d", grant_hold_cycles), UVM_LOW)
        `uvm_info("SCB_REPORT", $sformatf("RR Pointer Advances: %0d", rr_ptr_advances), UVM_LOW)
        if (failed_transactions > 0) begin
            `uvm_error("SCB_REPORT", "SCOREBOARD FAILURES DETECTED!")
        end else begin
            `uvm_info("SCB_REPORT", "ALL TRANSACTIONS PASSED!", UVM_LOW)
        end
    endfunction

endclass

`default_nettype wire