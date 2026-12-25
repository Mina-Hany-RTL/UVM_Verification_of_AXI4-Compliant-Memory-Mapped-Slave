interface axi4_mem_if#(parameter DATA_WIDTH = 32,
                       parameter ADDR_WIDTH = 10)
(input logic clk);

    logic rst_n, mem_en, mem_we;
    logic [ADDR_WIDTH-1:0] mem_addr;
    logic [DATA_WIDTH-1:0] mem_wdata, mem_rdata;


endinterface