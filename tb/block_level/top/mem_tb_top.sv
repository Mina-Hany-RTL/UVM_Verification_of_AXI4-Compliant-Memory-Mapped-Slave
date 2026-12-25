import uvm_pkg::*;
`include "uvm_macros.svh"
import mem_pkg::*;
import mem_tb_pkg::*;
module top;
    bit clk=1;
    initial forever #5 clk=~clk;

    axi4_mem_if mem_if (clk);
    axi4_memory dut (mem_if.clk, mem_if.rst_n, mem_if.mem_en, mem_if.mem_we, mem_if.mem_addr, mem_if.mem_wdata, mem_if.mem_rdata);

    initial begin
        uvm_config_db#(virtual axi4_mem_if)::set(null,"uvm_test_top","mem_if",mem_if);
        run_test("mem_test");
    end

endmodule