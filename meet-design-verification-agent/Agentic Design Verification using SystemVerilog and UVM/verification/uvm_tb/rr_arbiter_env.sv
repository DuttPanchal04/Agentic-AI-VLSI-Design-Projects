///////////////////////////////////////////////////////////////////////////////
// Environment: rr_arbiter_env
// Description: UVM environment for RR Arbiter - integrates agent, scoreboard, coverage
// Author: Verification Engineer Agent
// Updated for UVM 2020-3.2 / Verilator 5.052 compatibility
///////////////////////////////////////////////////////////////////////////////
`default_nettype none

class rr_arbiter_env extends uvm_env;

    //-------------------------------------------------------------------------
    // Components
    //-------------------------------------------------------------------------
    rr_arbiter_agent       agent;
    rr_arbiter_scoreboard  scoreboard;
    rr_arbiter_coverage    coverage;

    //-------------------------------------------------------------------------
    // Configuration
    //-------------------------------------------------------------------------
    bit enable_coverage = 1;

    //-------------------------------------------------------------------------
    // UVM Factory Registration
    //-------------------------------------------------------------------------
    `uvm_component_utils(rr_arbiter_env)

    //-------------------------------------------------------------------------
    // Constructor
    //-------------------------------------------------------------------------
    function new(string name = "rr_arbiter_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    //-------------------------------------------------------------------------
    // Build Phase
    //-------------------------------------------------------------------------
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        // Create agent
        agent = rr_arbiter_agent::type_id::create("agent", this);

        // Create scoreboard
        scoreboard = rr_arbiter_scoreboard::type_id::create("scoreboard", this);

        // Create coverage collector (optional)
        if (enable_coverage) begin
            coverage = rr_arbiter_coverage::type_id::create("coverage", this);
        end

        // Set agent to active mode
        uvm_config_db #(uvm_active_passive_enum)::set(this, "agent", "is_active", UVM_ACTIVE);
    endfunction

    //-------------------------------------------------------------------------
    // Connect Phase
    //-------------------------------------------------------------------------
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        // Connect agent monitor to scoreboard
        agent.monitor.ap_item.connect(scoreboard.input_fifo.analysis_export);
        agent.monitor.ap_output.connect(scoreboard.output_fifo.analysis_export);

        // Connect agent monitor to coverage
        if (enable_coverage && coverage != null) begin
            agent.monitor.ap_item.connect(coverage.analysis_export);
        end
    endfunction

endclass

`default_nettype wire