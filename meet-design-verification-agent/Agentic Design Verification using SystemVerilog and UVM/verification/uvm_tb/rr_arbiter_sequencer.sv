///////////////////////////////////////////////////////////////////////////////
// Sequencer: rr_arbiter_sequencer
// Description: UVM sequencer for RR Arbiter
// Author: Verification Engineer Agent
// Updated for UVM 2020-3.2 / Verilator 5.052 compatibility
///////////////////////////////////////////////////////////////////////////////
`default_nettype none

class rr_arbiter_sequencer extends uvm_sequencer #(rr_arbiter_seq_item);

    //-------------------------------------------------------------------------
    // UVM Factory Registration
    //-------------------------------------------------------------------------
    `uvm_component_utils(rr_arbiter_sequencer)

    //-------------------------------------------------------------------------
    // Constructor
    //-------------------------------------------------------------------------
    function new(string name = "rr_arbiter_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass

`default_nettype wire