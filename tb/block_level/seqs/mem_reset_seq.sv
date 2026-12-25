import uvm_pkg::*;
`include "uvm_macros.svh"

class reset_seq extends uvm_sequence #(mem_seq_item);

    `uvm_object_utils(reset_seq);

    mem_seq_item mem_item; 
    
    function new (string name="reset_seq");
        super.new(name);
    endfunction    

    task body;
        mem_item= mem_seq_item::type_id::create("mem_item");
        repeat(5) begin
        start_item(mem_item);
        mem_item.rst_n=0;
        assert(mem_item.randomize());
        finish_item(mem_item);        
        end
    endtask

endclass