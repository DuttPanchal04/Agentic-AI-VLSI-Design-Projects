///////////////////////////////////////////////////////////////////////////////
// Package: rr_arbiter_pkg
// Description: UVM package for RR Arbiter verification - includes all components
// Author: Verification Engineer Agent
///////////////////////////////////////////////////////////////////////////////
`default_nettype none

package rr_arbiter_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // Include all UVM components in dependency order
    // Base classes first, then derived classes
    `include "rr_arbiter_seq_item.sv"
    `include "rr_arbiter_sequencer.sv"
    `include "rr_arbiter_driver.sv"
    `include "rr_arbiter_monitor.sv"
    `include "rr_arbiter_agent.sv"
    `include "rr_arbiter_scoreboard.sv"
    `include "rr_arbiter_coverage.sv"
    `include "rr_arbiter_env.sv"
    `include "rr_arbiter_base_test.sv"      // Must be before directed/random tests (defines base_sequence)
    `include "rr_arbiter_directed_test.sv"  // Derives from rr_arbiter_base_test
    `include "rr_arbiter_random_test.sv"    // Derives from rr_arbiter_base_test

endpackage

`default_nettype wire