import uvm_pkg::*;
`include "uvm_macros.svh"

class mem_agent extends uvm_agent;

`uvm_component_utils(mem_agent);

mem_sqr sqr;
mem_driver drv;
mem_monitor mon;
mem_config mem_config_item;
uvm_analysis_port #(mem_seq_item) agt_ap;

function new(string name="mem_agent", uvm_component parent=null);

    super.new(name,parent);

endfunction


function void build_phase(uvm_phase phase);

super.build_phase(phase);

void'(uvm_config_db#(uvm_active_passive_enum)::get(this, "", "is_active", is_active));

if(!uvm_config_db#(mem_config)::get(this,"","mem_config_item",mem_config_item))
    `uvm_fatal("build_phase", "Unable to get configuration object");

mon=mem_monitor::type_id::create("mon",this);
agt_ap= new("agt_ap",this);
// ONLY build Driver and Sequencer if ACTIVE
        if (get_is_active() == UVM_ACTIVE) begin
            drv = mem_driver::type_id::create("drv", this);
            sqr = mem_sqr::type_id::create("sqr", this);
        end
endfunction

function void connect_phase(uvm_phase phase);

super.connect_phase(phase);

mon.mem_vif= mem_config_item.mem_vif;
if(get_is_active()==UVM_ACTIVE) begin
    drv.mem_vif= mem_config_item.mem_vif;
    drv.seq_item_port.connect(sqr.seq_item_export);
end    
mon.mon_ap.connect(agt_ap);

endfunction

endclass
