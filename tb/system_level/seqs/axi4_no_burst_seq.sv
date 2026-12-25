import uvm_pkg::*;
`include "uvm_macros.svh"

class axi4_no_burst_seq extends uvm_sequence #(axi4_seq_item);

    `uvm_object_utils(axi4_no_burst_seq);

    axi4_seq_item axi4_item;

    function new (string name="axi4_no_burst_seq");
        super.new(name);
    endfunction

    task body;

        axi4_item=axi4_seq_item::type_id::create("axi4_item");

        repeat(2000) begin
            start_item(axi4_item);
            axi4_item.ARESETn=1;
            axi4_item.ARLEN=0;
            axi4_item.ARSIZE=2;
            axi4_item.AWLEN=0;
            axi4_item.AWSIZE=2;
            axi4_item.AWVALID=1;
            axi4_item.WVALID=1;
            axi4_item.WLAST=1;
            axi4_item.BREADY=1;
            axi4_item.ARVALID=1;
            axi4_item.RREADY=1;
            assert(axi4_item.randomize());
            finish_item(axi4_item);
        end 
    endtask
endclass                