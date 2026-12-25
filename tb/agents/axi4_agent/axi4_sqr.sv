import uvm_pkg::*;
`include "uvm_macros.svh"

class axi4_sqr extends uvm_sequencer #(axi4_seq_item);

    `uvm_component_utils(axi4_sqr);
     function new (string name="axi4_sqr",uvm_component parent=null);
        super.new(name,parent);
    endfunction
endclass    