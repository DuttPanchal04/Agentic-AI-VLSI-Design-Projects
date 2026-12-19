///////////////////////////////////////////////////////////////////////////////
// Sequence Item: rr_arbiter_seq_item
// Description: Transaction class for RR Arbiter stimulus and checking
// Author: Verification Engineer Agent
// Updated for UVM 2020-3.2 / Verilator 5.052 compatibility
///////////////////////////////////////////////////////////////////////////////
`default_nettype none

class rr_arbiter_seq_item extends uvm_sequence_item;

    //-------------------------------------------------------------------------
    // Transaction Fields
    //-------------------------------------------------------------------------
    rand logic [1:0]      req;           // Request from two clients
    rand logic            grant_ready;   // Downstream ready (backpressure)
    logic                 grant_valid;   // Grant valid from DUT (output)
    logic [1:0]           grant;         // Grant selection from DUT (output)

    // Control fields
    rand int              stall_cycles;  // Number of cycles to hold grant_ready=0
    rand bit              is_reset;      // Flag to indicate reset transaction

    //-------------------------------------------------------------------------
    // Constraints
    //-------------------------------------------------------------------------
    constraint req_c {
        req dist {
            2'b00 := 10,  // Idle
            2'b01 := 30,  // Client 0 only
            2'b10 := 30,  // Client 1 only
            2'b11 := 30   // Both clients
        };
    }

    constraint grant_ready_c {
        grant_ready dist {
            1'b1 := 70,  // Ready most of the time
            1'b0 := 30   // Backpressure 30%
        };
    }

    constraint stall_cycles_c {
        stall_cycles dist {
            0       := 50,  // No stall
            [1:3]   := 30,  // Short stall
            [4:10]  := 15,  // Medium stall
            [11:20] := 5    // Long stall
        };
    }

    constraint is_reset_c {
        is_reset dist { 1'b0 := 99, 1'b1 := 1 };  // Rare reset
    }

    //-------------------------------------------------------------------------
    // UVM Factory Registration
    //-------------------------------------------------------------------------
    `uvm_object_utils_begin(rr_arbiter_seq_item)
        `uvm_field_int(req,           UVM_ALL_ON | UVM_BIN)
        `uvm_field_int(grant_ready,   UVM_ALL_ON | UVM_BIN)
        `uvm_field_int(grant_valid,   UVM_ALL_ON | UVM_BIN)
        `uvm_field_int(grant,         UVM_ALL_ON | UVM_BIN)
        `uvm_field_int(stall_cycles,  UVM_ALL_ON | UVM_DEC)
        `uvm_field_int(is_reset,      UVM_ALL_ON | UVM_BIN)
    `uvm_object_utils_end

    //-------------------------------------------------------------------------
    // Constructor
    //-------------------------------------------------------------------------
    function new(string name = "rr_arbiter_seq_item");
        super.new(name);
    endfunction

    //-------------------------------------------------------------------------
    // Convert to String
    //-------------------------------------------------------------------------
    function string convert2string();
        string s;
        s = $sformatf("req=%02b grant_ready=%0b grant_valid=%0b grant=%02b stall=%0d reset=%0b",
                      req, grant_ready, grant_valid, grant, stall_cycles, is_reset);
        return s;
    endfunction

    //-------------------------------------------------------------------------
    // Copy / Clone
    //-------------------------------------------------------------------------
    // Standard UVM clone method
    virtual function uvm_object clone();
        rr_arbiter_seq_item copy_obj;
        copy_obj = new();
        copy_obj.do_copy(this);
        return copy_obj;
    endfunction

    // Custom copy method for convenience
    function rr_arbiter_seq_item copy();
        rr_arbiter_seq_item copy_obj;
        copy_obj = new();
        copy_obj.do_copy(this);
        return copy_obj;
    endfunction

    virtual function void do_copy(uvm_object rhs);
        rr_arbiter_seq_item rhs_item;
        if (!$cast(rhs_item, rhs)) begin
            `uvm_fatal("DO_COPY", "Cast failed in do_copy")
        end
        super.do_copy(rhs);
        this.req           = rhs_item.req;
        this.grant_ready   = rhs_item.grant_ready;
        this.grant_valid   = rhs_item.grant_valid;
        this.grant         = rhs_item.grant;
        this.stall_cycles  = rhs_item.stall_cycles;
        this.is_reset      = rhs_item.is_reset;
    endfunction

    //-------------------------------------------------------------------------
    // Compare
    //-------------------------------------------------------------------------
    virtual function bit do_compare(uvm_object rhs, uvm_comparer comparer);
        rr_arbiter_seq_item rhs_item;
        bit result;
        if (!$cast(rhs_item, rhs)) begin
            `uvm_fatal("DO_COMPARE", "Cast failed in do_compare")
        end
        result = super.do_compare(rhs, comparer);
        result &= comparer.compare_field_int("req",           this.req,           rhs_item.req,           2);
        result &= comparer.compare_field_int("grant_ready",   this.grant_ready,   rhs_item.grant_ready,   1);
        result &= comparer.compare_field_int("grant_valid",   this.grant_valid,   rhs_item.grant_valid,   1);
        result &= comparer.compare_field_int("grant",         this.grant,         rhs_item.grant,         2);
        return result;
    endfunction

endclass

`default_nettype wire