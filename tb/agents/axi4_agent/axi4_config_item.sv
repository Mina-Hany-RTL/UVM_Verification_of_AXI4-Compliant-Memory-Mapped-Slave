import uvm_pkg::*;
`include "uvm_macros.svh"

class axi4_config_item extends uvm_object;
	`uvm_object_utils(axi4_config_item);
    virtual axi4_if vif;
    function new (string name="axi4_config_item");
        super.new(name);
    endfunction

endclass        