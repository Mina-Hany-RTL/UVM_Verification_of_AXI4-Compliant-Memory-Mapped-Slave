interface axi4_if #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 16
) (
    input logic ACLK
);
    // Reset Control Signal
    logic ARESETn;

    // Write address channel
    logic [ADDR_WIDTH-1:0] AWADDR;
    logic [7:0]            AWLEN;
    logic [2:0]            AWSIZE;
    logic                  AWVALID;
    logic                  AWREADY;

    // Write data channel
    logic [DATA_WIDTH-1:0] WDATA;
    logic                  WVALID;
    logic                  WLAST;
    logic                  WREADY;

    // Write response channel
    logic [1:0]            BRESP;
    logic                  BVALID;
    logic                  BREADY;

    // Read address channel
    logic [ADDR_WIDTH-1:0] ARADDR;
    logic [7:0]            ARLEN;
    logic [2:0]            ARSIZE;
    logic                  ARVALID;
    logic                  ARREADY;

    // Read data channel
    logic [DATA_WIDTH-1:0] RDATA;
    logic [1:0]            RRESP;
    logic                  RVALID;
    logic                  RLAST;
    logic                  RREADY;


    // =========================================================
    // Clocking Blocks
    // =========================================================

    // 1. Driver Clocking Block (Applies 1ns hold delay to outputs)
    clocking drv_cb @(posedge ACLK);
        default input #1step output #1ns;
        
        // Driver drives these OUT to the DUT
        output AWVALID, AWADDR, AWLEN, AWSIZE, WVALID, WDATA, WLAST, BREADY, ARVALID, ARADDR, ARLEN, ARSIZE, RREADY;
        // Driver reads these IN from the DUT
        input  AWREADY, WREADY, BVALID, BRESP, ARREADY, RVALID, RDATA, RRESP, RLAST;
    endclocking

    // 2. Monitor Clocking Block (Only samples inputs, 1 step before the clock edge)
    clocking mon_cb @(posedge ACLK);
        default input #1step output #1ns;
        // Monitor strictly reads all signals
        input AWVALID, AWREADY, AWADDR, AWLEN, AWSIZE, WVALID, WREADY, WDATA, WLAST, BVALID, BREADY, BRESP, ARVALID, ARREADY, 
        ARADDR, ARLEN, ARSIZE, RVALID, RREADY, RDATA, RRESP, RLAST;
    endclocking


    // =========================================================
    // SYSTEMVERILOG ASSERTIONS (SVA)
    // =========================================================

    // 1. ASYNCHRONOUS RESET CHECK (Immediate Assertion)
    always @(negedge ARESETn) begin
        #1; // Wait for DUT non-blocking assignments (<=) to settle
        assert_async_reset: assert (
            AWREADY === 1'b1 &&
            WREADY  === 1'b0 &&
            BVALID  === 1'b0 &&
            BRESP   === 2'b00 &&
            ARREADY === 1'b1 &&
            RVALID  === 1'b0 &&
            RRESP   === 2'b00 &&
            RLAST   === 1'b0
        ) else $error("SVA_ERR: DUT outputs failed to reset asynchronously upon negedge ARESETn");
    end

    // 2. SYNCHRONOUS HANDSHAKE CHECKS (Concurrent Assertions)

    property p_w_stable;
        @(posedge ACLK) disable iff (!ARESETn)
        (WVALID && !WREADY) |=> ($stable(WDATA) && $stable(WLAST) && WVALID);
    endproperty
    A_W_STABLE: assert property (p_w_stable)
        else $error("[SVA] W signals changed while waiting for WREADY");

    property p_bresp_valid_code;
        @(posedge ACLK) disable iff (!ARESETn)
        BVALID |-> (BRESP inside {2'b00, 2'b10});
    endproperty
    A_BRESP_VALID_CODE: assert property (p_bresp_valid_code)
        else $error("[SVA] Invalid BRESP code: %0b", BRESP);

    property p_rresp_valid_code;
        @(posedge ACLK) disable iff (!ARESETn)
        RVALID |-> (RRESP inside {2'b00, 2'b10});
    endproperty
    A_RRESP_VALID_CODE: assert property (p_rresp_valid_code)
        else $error("[SVA] Invalid RRESP code: %0b", RRESP);

    property p_b_handshake_done;
        @(posedge ACLK) disable iff (!ARESETn)
        (BVALID && BREADY) |=> !BVALID;
    endproperty
    A_B_HANDSHAKE_DONE: assert property (p_b_handshake_done)
        else $error("[SVA] BVALID did not deassert after handshake");    
    
    // =========================================================
    // COVER PROPERTIES (prove the assertion antecedents happen)
    // =========================================================
    cp_w_stall:  cover property (@(posedge ACLK) disable iff (!ARESETn) WVALID  && !WREADY);

endinterface