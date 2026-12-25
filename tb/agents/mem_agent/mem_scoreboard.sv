import uvm_pkg::*;
`include "uvm_macros.svh"

class mem_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(mem_scoreboard);

    uvm_analysis_export #(mem_seq_item) sb_export;
    uvm_tlm_analysis_fifo #(mem_seq_item) sb_fifo;
    mem_seq_item sb_item;
    logic [31:0] mem_rdata_ref;
    bit [31:0] memory [0:1023];
    int correct_count=0,error_count=0;

    function new (string name="mem_scoreboard",uvm_component parent= null);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sb_export= new("sb_export",this);
        sb_fifo= new("sb_fifo",this);
    endfunction    

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        sb_export.connect(sb_fifo.analysis_export);
    endfunction


    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        forever begin
            sb_fifo.get(sb_item);
            ref_model(sb_item);
            //Checks only when Read Operation
            if (sb_item.rst_n == 1 && sb_item.mem_en == 1 && sb_item.mem_we == 0) begin
                if(sb_item.mem_rdata != mem_rdata_ref) begin
                    error_count++;
                    `uvm_error("run_phase",$sformatf("Wrong Output,Transaction received by DUT: %s
                    while the reference output: %d",sb_item.convert2string(),mem_rdata_ref));
                end

                else begin
                    correct_count++;
                    `uvm_info("run_phase",$sformatf("Correct Output, Transaction_received: %s",
                    sb_item.convert2string()),UVM_HIGH);
                end
            end
        end
    endtask

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("report_phase",$sformatf("Total Successful Transactions= %d",correct_count),UVM_LOW);
        `uvm_info("report_phase",$sformatf("Total failed Transactions= %d",error_count),UVM_LOW);
    endfunction
    task ref_model(ref mem_seq_item seq_item);
        if(!seq_item.rst_n)
            mem_rdata_ref=0;
        else if(seq_item.mem_en) begin
            if(seq_item.mem_we)
                memory[seq_item.mem_addr]= seq_item.mem_wdata;
            else
                mem_rdata_ref= memory[seq_item.mem_addr];     
        end    
    endtask

endclass