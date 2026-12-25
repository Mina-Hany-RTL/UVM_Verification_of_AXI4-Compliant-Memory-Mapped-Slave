import uvm_pkg::*;
`include "uvm_macros.svh"

class main_seq extends uvm_sequence #(mem_seq_item);

    `uvm_object_utils(main_seq);

    mem_seq_item mem_item;

    function new (string name="main_seq");
        super.new(name);
    endfunction

    task body;

        mem_item=mem_seq_item::type_id::create("mem_item");

        repeat(1000) begin
            start_item(mem_item);
            mem_item.rst_n=1;
            assert(mem_item.randomize());
            finish_item(mem_item);
        end
        start_item(mem_item);
        mem_item.rst_n=1;
        mem_item.mem_en=1;
        mem_item.mem_we=1;
        mem_item.mem_addr=0;
        mem_item.mem_wdata=15;
        finish_item(mem_item);
        start_item(mem_item);
        mem_item.rst_n=1;
        mem_item.mem_en=1;
        mem_item.mem_we=0;
        mem_item.mem_addr=0;
        mem_item.mem_wdata=30;
        finish_item(mem_item);
        #20; 
    endtask
endclass                