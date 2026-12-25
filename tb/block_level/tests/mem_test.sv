import uvm_pkg::*;
`include "uvm_macros.svh"

class mem_test extends uvm_test;

    `uvm_component_utils(mem_test);

    mem_env env;
    mem_config config_item;
    reset_seq reset_seq_inst;
    main_seq main_seq_inst;

    function new (string name="mem_test",uvm_component parent=null);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env=mem_env::type_id::create("env",this);
        config_item=mem_config::type_id::create("config_item");
        main_seq_inst=main_seq::type_id::create("main_seq_inst");
        reset_seq_inst=reset_seq::type_id::create("reset_seq_inst");

        if(!uvm_config_db#(virtual axi4_mem_if)::get(this,"","mem_if",config_item.mem_vif))
            `uvm_fatal("build_phase","unable to get virtual interface");

        uvm_config_db#(mem_config)::set(this,"*","mem_config_item",config_item);    

    endfunction

    task run_phase(uvm_phase phase);

        super.run_phase(phase);
        phase.raise_objection(this);
        `uvm_info("run_phase","reset is asserted",UVM_LOW);
        reset_seq_inst.start(env.agt.sqr);
         `uvm_info("run_phase","reset is deasserted",UVM_LOW);
        
         `uvm_info("run_phase","Stimulus Generation started",UVM_LOW);
         main_seq_inst.start(env.agt.sqr);
         `uvm_info("run_phase","Stimulus Generation finished",UVM_LOW);
         phase.drop_objection(this);
    endtask
endclass