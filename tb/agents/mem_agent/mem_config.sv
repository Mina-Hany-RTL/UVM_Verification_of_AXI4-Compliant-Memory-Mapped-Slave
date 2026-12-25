import uvm_pkg::*;
`include "uvm_macros.svh"

class mem_config extends uvm_object;
    `uvm_object_utils(mem_config);
    virtual axi4_mem_if mem_vif;
    function new (string name="mem_config");
        super.new(name);
    endfunction

endclass        