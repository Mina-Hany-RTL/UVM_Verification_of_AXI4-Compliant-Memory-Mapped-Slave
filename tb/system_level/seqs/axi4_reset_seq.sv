import uvm_pkg::*;
`include "uvm_macros.svh"

class axi4_reset_seq extends uvm_sequence #(axi4_seq_item);

    `uvm_object_utils(axi4_reset_seq);

    axi4_seq_item axi4_item; 
    
    function new (string name="axi4_reset_seq");
        super.new(name);
    endfunction    

    task body;
        axi4_item= axi4_seq_item::type_id::create("axi4_item");
        repeat(2) begin
            start_item(axi4_item);
            axi4_item.ARESETn=0;
            assert(axi4_item.randomize());
            finish_item(axi4_item);        
        end
    endtask

endclass