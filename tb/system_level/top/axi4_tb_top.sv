import uvm_pkg::*;
`include "uvm_macros.svh"
import axi4_slave_pkg::*;
import axi4_slave_pkg::axi4_delay_test;
module top;

bit clk;

initial begin
    forever #5 clk=~clk;
end

axi4_if vif (clk);

axi4_mem_if mem_if (clk);

axi4 dut (.ACLK(vif.ACLK),
        .ARESETn(vif.ARESETn),
        
        // Write Address Channel
        .AWADDR(vif.AWADDR),
        .AWLEN(vif.AWLEN),
        .AWSIZE(vif.AWSIZE),
        .AWVALID(vif.AWVALID),
        .AWREADY(vif.AWREADY),
        
        // Write Data Channel
        .WDATA(vif.WDATA),
        .WVALID(vif.WVALID),
        .WLAST(vif.WLAST),
        .WREADY(vif.WREADY),
        
        // Write Response Channel
        .BRESP(vif.BRESP),
        .BVALID(vif.BVALID),
        .BREADY(vif.BREADY),
        
        // Read Address Channel
        .ARADDR(vif.ARADDR),
        .ARLEN(vif.ARLEN),
        .ARSIZE(vif.ARSIZE),
        .ARVALID(vif.ARVALID),
        .ARREADY(vif.ARREADY),
        
        // Read Data Channel
        .RDATA(vif.RDATA),
        .RRESP(vif.RRESP),
        .RVALID(vif.RVALID),
        .RLAST(vif.RLAST),
        .RREADY(vif.RREADY)
    );
    
    // Hardwire the testbench interface to the DUT's internal memory signals
    assign mem_if.clk       = dut.ACLK;
    assign mem_if.rst_n     = dut.ARESETn;
    assign mem_if.mem_en    = dut.mem_en;
    assign mem_if.mem_we    = dut.mem_we;
    assign mem_if.mem_addr  = dut.mem_addr;
    assign mem_if.mem_wdata = dut.mem_wdata;
    assign mem_if.mem_rdata = dut.mem_rdata;
    
    initial begin
        uvm_config_db#(virtual axi4_if)::set(null,"uvm_test_top","vif",vif);
        uvm_config_db#(virtual axi4_mem_if)::set(null,"uvm_test_top","mem_vif",mem_if);
        run_test();
    end    


endmodule