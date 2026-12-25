import uvm_pkg::*;
`include "uvm_macros.svh"

class mem_driver extends uvm_driver #(mem_seq_item);

    `uvm_component_utils(mem_driver);

    virtual axi4_mem_if mem_vif;
    mem_seq_item mem_item;

    function new (string name="mem_driver",uvm_component parent=null);
        super.new(name,parent);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        forever begin
            seq_item_port.get_next_item(mem_item);
            @(negedge mem_vif.clk);
            mem_vif.rst_n = mem_item.rst_n;
            mem_vif.mem_en = mem_item.mem_en;
            mem_vif.mem_we = mem_item.mem_we;
            mem_vif.mem_addr = mem_item.mem_addr;
            mem_vif.mem_wdata = mem_item.mem_wdata;
            seq_item_port.item_done();
        end
    endtask
endclass                    

