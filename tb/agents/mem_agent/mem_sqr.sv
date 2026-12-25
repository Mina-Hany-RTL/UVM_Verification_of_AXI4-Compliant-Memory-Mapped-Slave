import uvm_pkg::*;
`include "uvm_macros.svh"

class mem_sqr extends uvm_sequencer #(mem_seq_item);

    `uvm_component_utils(mem_sqr);
     function new (string name="mem_sqr",uvm_component parent=null);
        super.new(name,parent);
    endfunction
endclass    