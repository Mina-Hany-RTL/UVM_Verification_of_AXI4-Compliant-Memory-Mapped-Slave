import uvm_pkg::*;
`include "uvm_macros.svh"
class mem_seq_item extends uvm_sequence_item;

    `uvm_object_utils(mem_seq_item);
    bit rst_n;
    rand bit mem_en, mem_we;
    rand bit [9:0] mem_addr;
    rand bit [31:0] mem_wdata;
    bit [31:0] mem_rdata;


    function new(string name= "mem_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("%s rst_n=%d, mem_en=%d, mem_we=%d, mem_addr=%d, mem_wdata=%d, mem_rdata=%d ",
                super.convert2string,rst_n,mem_en,mem_we,mem_addr,mem_wdata,mem_rdata);
    endfunction            
    constraint enable{
        mem_en dist {1:=80, 0:=20};
    } 
    constraint rd_wr {
        mem_we dist {1:=50, 0:=50};
    } 
    constraint write_data{
        mem_wdata dist {0:=10, 32'hFFFF_FFFF:=10, [1:32'hFFFF_FFFE] :/ 80};
    }
endclass