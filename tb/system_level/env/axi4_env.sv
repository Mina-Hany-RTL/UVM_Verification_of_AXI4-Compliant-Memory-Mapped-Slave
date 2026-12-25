import uvm_pkg::*;
`include "uvm_macros.svh"
import mem_pkg::*;

class axi4_env extends uvm_env;
    `uvm_component_utils(axi4_env);

    // Agents
    axi4_agent  axi_agt;
    mem_agent   mem_agt; 
    
    // Checkers (Scoreboards)
    axi4_scoreboard axi_scb;
    mem_scoreboard  mem_scb; // Your previously built memory checker
    
    // Coverage
    axi4_coverage   axi_cov;
    mem_coverage    mem_cov; // Your previously built memory coverage

    function new(string name="axi4_env", uvm_component parent=null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        
        // 1. Force the memory agent to be PASSIVE (Monitor only)
        uvm_config_db#(uvm_active_passive_enum)::set(this, "mem_agt", "is_active", UVM_PASSIVE);
        
        // 2. Force the AXI agent to be ACTIVE (Driver + Monitor)
        uvm_config_db#(uvm_active_passive_enum)::set(this, "axi_agt", "is_active", UVM_ACTIVE);

        // Build the components
        axi_agt = axi4_agent::type_id::create("axi_agt", this);
        mem_agt = mem_agent::type_id::create("mem_agt", this);
        
        axi_scb = axi4_scoreboard::type_id::create("axi_scb", this);
        mem_scb = mem_scoreboard::type_id::create("mem_scb", this);
        
        axi_cov = axi4_coverage::type_id::create("axi_cov", this);
        mem_cov = mem_coverage::type_id::create("mem_cov", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        
        // Connect AXI Agent to AXI Checker & Coverage
        axi_agt.agt_ap.connect(axi_scb.sb_export);
        axi_agt.agt_ap.connect(axi_cov.cov_export);
        
        // Connect Memory Agent to Memory Checker & Coverage
        mem_agt.agt_ap.connect(mem_scb.sb_export);
        mem_agt.agt_ap.connect(mem_cov.cov_export);
    endfunction
endclass