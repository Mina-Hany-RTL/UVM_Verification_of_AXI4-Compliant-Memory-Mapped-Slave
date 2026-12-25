import uvm_pkg::*;
`include "uvm_macros.svh"

class axi4_delay_test extends axi4_test;

    `uvm_component_utils(axi4_delay_test);

    function new(string name = "axi4_delay_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        // 1. Register the factory override BEFORE building the environment
        axi4_driver::type_id::set_type_override(axi4_delay_driver::get_type());
        super.build_phase(phase);
    endfunction


endclass