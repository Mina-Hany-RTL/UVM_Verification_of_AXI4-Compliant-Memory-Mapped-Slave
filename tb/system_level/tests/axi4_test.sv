import uvm_pkg::*;
`include "uvm_macros.svh"
import axi4_slave_pkg::*;
import mem_pkg::*;

class axi4_test extends uvm_test;

    `uvm_component_utils(axi4_test);

    axi4_env env;
    axi4_config_item config_item;
    mem_config mem_config_item;
    axi4_reset_seq reset_seq_inst;
    axi4_no_burst_seq no_burst_seq_inst;

    function new (string name="axi4_test",uvm_component parent=null);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env=axi4_env::type_id::create("env",this);
        config_item=axi4_config_item::type_id::create("config_item");
        mem_config_item = mem_config::type_id::create("mem_config_item");
        no_burst_seq_inst=axi4_no_burst_seq::type_id::create("no_burst_seq_inst");
        reset_seq_inst=axi4_reset_seq::type_id::create("reset_seq_inst");

        if(!uvm_config_db#(virtual axi4_if)::get(this,"","vif",config_item.vif))
            `uvm_fatal("build_phase","unable to get virtual interface");

        if(!uvm_config_db#(virtual axi4_mem_if)::get(this,"","mem_vif",mem_config_item.mem_vif))
            `uvm_fatal("build_phase","unable to get virtual interface");

        uvm_config_db#(axi4_config_item)::set(this,"*","config_item",config_item); 
        uvm_config_db#(mem_config)::set(this,"*","mem_config_item",mem_config_item);           

    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        
        `uvm_info(get_type_name(), "Printing UVM Root Topology:", UVM_LOW)
        uvm_top.print_topology();
    endfunction

    task run_phase(uvm_phase phase);

        super.run_phase(phase);
        phase.raise_objection(this);
        `uvm_info("run_phase","reset is asserted",UVM_LOW);
        reset_seq_inst.start(env.axi_agt.sqr);
        `uvm_info("run_phase","reset is deasserted",UVM_LOW);
        
        `uvm_info("run_phase","Stimulus Generation started",UVM_LOW);
        no_burst_seq_inst.start(env.axi_agt.sqr);
        `uvm_info("run_phase","Stimulus Generation finished",UVM_LOW);
        phase.drop_objection(this);

    endtask

endclass