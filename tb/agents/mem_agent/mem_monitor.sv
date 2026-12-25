import uvm_pkg::*;
`include "uvm_macros.svh"


class mem_monitor extends uvm_monitor;

`uvm_component_utils(mem_monitor);

    virtual axi4_mem_if mem_vif;
    mem_seq_item mem_rsp_item;
    uvm_analysis_port #(mem_seq_item) mon_ap;

    function new (string name="mem_monitor", uvm_component parent=null);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        mon_ap = new("mon_ap",this);
    endfunction    

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        forever begin
        @(posedge mem_vif.clk);
        
        // 1. RESET CONDITION: Check this first
        if (!mem_vif.rst_n) begin
            mem_rsp_item = mem_seq_item::type_id::create("mem_rsp_item");
            mem_rsp_item.rst_n = mem_vif.rst_n;
            mem_rsp_item.mem_en   = mem_vif.mem_en;
            mem_rsp_item.mem_we   = mem_vif.mem_we;
            mem_rsp_item.mem_addr = mem_vif.mem_addr;
            // Broadcast immediately so the Scoreboard can clear its registers
            mon_ap.write(mem_rsp_item); 
        end
        // 2. Reset deasserted
        else begin
            mem_rsp_item = mem_seq_item::type_id::create("mem_rsp_item");
            mem_rsp_item.rst_n    = mem_vif.rst_n;
            mem_rsp_item.mem_en   = mem_vif.mem_en;
            mem_rsp_item.mem_we   = mem_vif.mem_we;
            mem_rsp_item.mem_addr = mem_vif.mem_addr;
            
            if (mem_rsp_item.mem_we == 1) begin
                // Write Operation
                mem_rsp_item.mem_wdata = mem_vif.mem_wdata;
                mon_ap.write(mem_rsp_item);
            end 
            else begin
                // Read Operation (Delayed by 1 cycle)
                fork 
                    begin
                        mem_seq_item local_item = mem_rsp_item; 
                        @(posedge mem_vif.clk); 
                        local_item.mem_rdata = mem_vif.mem_rdata;
                        mon_ap.write(local_item);
                    end
                join_none
            end
        end
    end
    endtask

endclass


