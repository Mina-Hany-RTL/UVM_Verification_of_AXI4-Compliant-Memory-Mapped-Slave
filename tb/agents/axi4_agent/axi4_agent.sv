import uvm_pkg::*;
`include "uvm_macros.svh"

class axi4_agent extends uvm_agent;

`uvm_component_utils(axi4_agent);

axi4_sqr sqr;
axi4_driver drv;
axi4_monitor mon;
axi4_config_item config_item;
uvm_analysis_port #(axi4_seq_item) agt_ap;

function new(string name="axi4_agent", uvm_component parent=null);

    super.new(name,parent);

endfunction


function void build_phase(uvm_phase phase);

super.build_phase(phase);

if(!uvm_config_db#(axi4_config_item)::get(this,"","config_item",config_item))
    `uvm_fatal("build_phase", "Unable to get configuration object");

sqr=axi4_sqr::type_id::create("sqr",this);    
drv=axi4_driver::type_id::create("drv",this);
mon=axi4_monitor::type_id::create("mon",this);
agt_ap= new("agt_ap",this);
endfunction

function void connect_phase(uvm_phase phase);

super.connect_phase(phase);

drv.vif= config_item.vif;
mon.vif= config_item.vif;
drv.seq_item_port.connect(sqr.seq_item_export);
mon.mon_ap.connect(agt_ap);

endfunction

endclass
