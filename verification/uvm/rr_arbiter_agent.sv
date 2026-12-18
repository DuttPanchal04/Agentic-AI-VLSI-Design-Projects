///////////////////////////////////////////////////////////////////////////////
// Agent: rr_arbiter_agent
// Description: UVM agent for RR Arbiter - encapsulates driver, monitor, sequencer
// Author: Verification Engineer Agent
///////////////////////////////////////////////////////////////////////////////
`default_nettype none

class rr_arbiter_agent extends uvm_agent;

    //-------------------------------------------------------------------------
    // Components
    //-------------------------------------------------------------------------
    rr_arbiter_driver    driver;
    rr_arbiter_monitor   monitor;
    rr_arbiter_sequencer sequencer;

    //-------------------------------------------------------------------------
    // Configuration
    //-------------------------------------------------------------------------
    uvm_active_passive_enum is_active = UVM_ACTIVE;

    //-------------------------------------------------------------------------
    // Virtual Interface
    //-------------------------------------------------------------------------
    virtual rr_arbiter_if.drv_port drv_vif;
    virtual rr_arbiter_if.mon_port mon_vif;

    //-------------------------------------------------------------------------
    // UVM Factory Registration
    //-------------------------------------------------------------------------
    `uvm_component_utils(rr_arbiter_agent)

    //-------------------------------------------------------------------------
    // Constructor
    //-------------------------------------------------------------------------
    function new(string name = "rr_arbiter_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    //-------------------------------------------------------------------------
    // Build Phase
    //-------------------------------------------------------------------------
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        // Get virtual interfaces from config_db
        if (!uvm_config_db #(virtual rr_arbiter_if.drv_port)::get(this, "", "drv_vif", drv_vif)) begin
            `uvm_fatal("BUILD_PHASE", "Driver virtual interface not found in config_db")
        end
        if (!uvm_config_db #(virtual rr_arbiter_if.mon_port)::get(this, "", "mon_vif", mon_vif)) begin
            `uvm_fatal("BUILD_PHASE", "Monitor virtual interface not found in config_db")
        end

        // Create monitor (always created)
        monitor = rr_arbiter_monitor::type_id::create("monitor", this);
        uvm_config_db #(virtual rr_arbiter_if.mon_port)::set(this, "monitor", "vif", mon_vif);

        // Create driver and sequencer only in ACTIVE mode
        if (is_active == UVM_ACTIVE) begin
            driver    = rr_arbiter_driver::type_id::create("driver", this);
            sequencer = rr_arbiter_sequencer::type_id::create("sequencer", this);
            uvm_config_db #(virtual rr_arbiter_if.drv_port)::set(this, "driver", "vif", drv_vif);
        end
    endfunction

    //-------------------------------------------------------------------------
    // Connect Phase
    //-------------------------------------------------------------------------
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (is_active == UVM_ACTIVE) begin
            driver.seq_item_port.connect(sequencer.seq_item_export);
        end
    endfunction

endclass

`default_nettype wire