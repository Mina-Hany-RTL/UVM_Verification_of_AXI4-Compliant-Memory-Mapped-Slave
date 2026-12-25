import uvm_pkg::*;
`include "uvm_macros.svh"

class axi4_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(axi4_scoreboard);

    uvm_analysis_export #(axi4_seq_item) sb_export;
    uvm_tlm_analysis_fifo #(axi4_seq_item) sb_fifo;
    axi4_seq_item sb_item;
    bit [31:0] golden_mem [1024];
    int correct_count=0,error_count=0;

    function new (string name="axi4_scoreboard",uvm_component parent= null);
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
            if (sb_item.ARESETn == 1'b0) begin
                if (check_reset(sb_item)) correct_count++;
                else error_count++;
            end 
            else if (sb_item.AWVALID && sb_item.AWREADY) begin
                if (predict_write(sb_item)) correct_count++;
                else error_count++;
            end 
            else if (sb_item.ARVALID && sb_item.ARREADY) begin
                if (predict_read(sb_item)) correct_count++;
                else error_count++;
            end
        end
    endtask

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("report_phase",$sformatf("Total Successful Transactions= %d",correct_count),UVM_LOW);
        `uvm_info("report_phase",$sformatf("Total failed Transactions= %d",error_count),UVM_LOW);
    endfunction
    
    function bit predict_write(axi4_seq_item item);
        int word_addr;
        bit valid_addr;
        bit boundary_cross;
        bit success = 1; // Default to pass
    
        // Convert byte address to word address
        word_addr = item.AWADDR >> 2;
    
        // Add the 2'b00 alignment check
        valid_addr = (word_addr < 1024) && (item.AWADDR[1:0] == 2'b00);
    
        // Check 4KB boundary crossing (12'hFFF)
        boundary_cross = ((item.AWADDR & 12'hFFF) + (item.AWLEN << item.AWSIZE)) > 12'hFFF;
    
        if (valid_addr && !boundary_cross) begin
            golden_mem[word_addr] = item.WDATA;

            if (item.BRESP !== 2'b00) begin
                `uvm_error("SCB_FAIL", "Expected BRESP OKAY (00)");
                success = 0;
            end
        end else begin
            if (item.BRESP !== 2'b10) begin
                `uvm_error("SCB_FAIL", "Expected BRESP SLVERR (10) for invalid access");
                success = 0;
            end
        end
    
        return success;
    endfunction

    function bit predict_read(axi4_seq_item item);
        int word_addr;
        bit valid_addr;
        bit boundary_cross;
        bit [31:0] expected_data;
        bit success = 1;
    
        word_addr = item.ARADDR >> 2;

        // Add the 2'b00 alignment check
        valid_addr = (word_addr < 1024) && (item.ARADDR[1:0] == 2'b00);
        
        boundary_cross = ((item.ARADDR & 12'hFFF) + (item.ARLEN << item.ARSIZE)) > 12'hFFF;
    
        if (valid_addr && !boundary_cross) begin
            expected_data = golden_mem[word_addr];
        
            if (item.RDATA !== expected_data) begin
                `uvm_error("SCB_FAIL", $sformatf("Data Mismatch. Expected: %0h, Got: %0h", expected_data, item.RDATA));
                success = 0;
            end
            if (item.RRESP !== 2'b00) begin
                `uvm_error("SCB_FAIL", "Expected RRESP OKAY (00)");
                success = 0;
            end
            
        end else begin
            if (item.RDATA !== 32'b0) begin
                `uvm_error("SCB_FAIL", "Expected RDATA to be 0 for invalid read");
                success = 0;
            end
            if (item.RRESP !== 2'b10) begin
                `uvm_error("SCB_FAIL", "Expected RRESP SLVERR (10)");
                success = 0;
            end
        end
        if (item.RLAST !== 1'b1) begin 
            `uvm_error("SCB_FAIL", "Expected RLAST to be 1 for a single-beat transfer")
            success = 0;
        end
        return success;
    endfunction

    function bit check_reset(axi4_seq_item item);
        bit success = 1;
    
        if (item.AWREADY !== 1'b1) begin `uvm_error("SCB_RST", "AWREADY did not clear to 1"); success = 0; end
        if (item.WREADY  !== 1'b0) begin `uvm_error("SCB_RST", "WREADY did not clear to 0"); success = 0; end
        if (item.BVALID  !== 1'b0) begin `uvm_error("SCB_RST", "BVALID did not clear to 0"); success = 0; end
        if (item.BRESP   !== 2'b00) begin `uvm_error("SCB_RST", "BRESP did not clear to 00"); success = 0; end
        if (item.ARREADY !== 1'b1) begin `uvm_error("SCB_RST", "ARREADY did not clear to 1"); success = 0; end
        if (item.RVALID  !== 1'b0) begin `uvm_error("SCB_RST", "RVALID did not clear to 0"); success = 0; end
        if (item.RLAST   !== 1'b0) begin `uvm_error("SCB_RST", "RLAST did not clear to 0"); success = 0; end
    
        return success;
    endfunction

endclass