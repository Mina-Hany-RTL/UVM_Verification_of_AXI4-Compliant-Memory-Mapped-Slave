import uvm_pkg::*;
`include "uvm_macros.svh"
class axi4_seq_item extends uvm_sequence_item;

    `uvm_object_utils(axi4_seq_item);

    // Reset control signal
    logic ARESETn;

    // Write address channel
    rand logic [15:0]           AWADDR;
    rand logic [7:0]            AWLEN;
    rand logic [2:0]            AWSIZE;
    logic                       AWVALID;
    logic                       AWREADY;

    // Write data channel
    rand logic [31:0]           WDATA;
    logic                       WVALID;
    logic                       WLAST;
    logic                       WREADY;

    // Write response channel
    logic [1:0]                 BRESP;
    logic                       BVALID;
    logic                       BREADY;

    // Read address channel
    rand logic [15:0]           ARADDR;
    rand logic [7:0]            ARLEN;
    rand logic [2:0]            ARSIZE;
    logic                       ARVALID;
    logic                       ARREADY;

    // Read data channel
    logic [31:0]                RDATA;
    logic [1:0]                 RRESP;
    logic                       RVALID;
    logic                       RLAST;
    logic                       RREADY;

    // Constructor
    function new(string name= "axi4_seq_item");
        super.new(name);
    endfunction

    // ---------------------------------------------------------
    // Method 1: Inputs to DUT (Master -> Slave)
    // ---------------------------------------------------------
    function string convert2string_inputs();
        return $sformatf("DUT INPUTS  | AWADDR=0x%0h AWLEN=%0d AWSIZE=%0d AWVALID=%0b | WDATA=0x%0h WVALID=%0b WLAST=%0b | BREADY=%0b | ARADDR=0x%0h ARLEN=%0d ARSIZE=%0d ARVALID=%0b | RREADY=%0b",
            AWADDR, AWLEN, AWSIZE, AWVALID, 
            WDATA, WVALID, WLAST, 
            BREADY, 
            ARADDR, ARLEN, ARSIZE, ARVALID, 
            RREADY);
    endfunction

    // ---------------------------------------------------------
    // Method 2: Outputs from DUT (Slave -> Master)
    // ---------------------------------------------------------
    function string convert2string_outputs();
        return $sformatf("DUT OUTPUTS | AWREADY=%0b | WREADY=%0b | BRESP=0x%0h BVALID=%0b | ARREADY=%0b | RDATA=0x%0h RRESP=0x%0h RVALID=%0b RLAST=%0b",
            AWREADY, 
            WREADY, 
            BRESP, BVALID, 
            ARREADY, 
            RDATA, RRESP, RVALID, RLAST);
    endfunction 
    
    // ---------------------------------------------------------
    // Standard UVM convert2string (Combines both)
    // ---------------------------------------------------------
    virtual function string convert2string();
        return $sformatf("\n  %s\n  %s", convert2string_inputs(), convert2string_outputs());
    endfunction

    //------------------------------------------------------
    // Constraints
    //-------------------------------------------------------

    constraint address_size {ARSIZE==2; AWSIZE==2;}
    constraint avoiding_undefined_behaviour {
    ARADDR != AWADDR;
    }   

    constraint address {ARADDR dist {0:/20, 16'h0FFC:/20, [1:16'h0FFE]:/80, [16'h1000:$]:/30};
                        AWADDR dist {0:/20, 16'h0FFC:/20, [1:16'h0FFE]:/80, [16'h1000:$]:/30};
    }

    constraint burst_length {AWLEN==0; ARLEN==0;}                      
    constraint write_data {WDATA dist {0:/20, 32'hFFFF_FFFF:/20, [1:32'hFFFF_FFFE]:/80};}

endclass