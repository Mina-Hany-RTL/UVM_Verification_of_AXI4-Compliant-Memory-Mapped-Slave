import uvm_pkg::*;
`include "uvm_macros.svh"

class mem_env extends uvm_env;

    `uvm_component_utils(mem_env);

    mem_scoreboard sb;
    mem_agent agt;
    mem_coverage cov;

    function new(string name="mem_env",uvm_component parent=null);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sb=mem_scoreboard::type_id::create("sb",this);
        agt=mem_agent::type_id::create("agt",this);
        cov=mem_coverage::type_id::create("cov",this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agt.agt_ap.connect(sb.sb_export);
        agt.agt_ap.connect(cov.cov_export);
    endfunction            
endclass