import uvm_pkg::*;
`include "uvm_macros.svh"


class axi4_monitor extends uvm_monitor;

`uvm_component_utils(axi4_monitor);

    virtual axi4_if vif;
    axi4_seq_item wr_item,rd_item,rstn_item;
    uvm_analysis_port #(axi4_seq_item) mon_ap;

    function new (string name="axi4_monitor", uvm_component parent=null);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        mon_ap = new("mon_ap",this);
    endfunction    

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        
        fork
            // ----------------------------------------------------
            // THREAD 1: Monitor Write Transactions
            // ----------------------------------------------------
            forever begin
                wr_item = axi4_seq_item::type_id::create("wr_item");
                
                // 1. Wait for Write Address Handshake
                @(vif.mon_cb iff (vif.mon_cb.AWVALID && vif.mon_cb.AWREADY));
                wr_item.AWVALID = vif.mon_cb.AWVALID;
                wr_item.AWREADY = vif.mon_cb.AWREADY;
                wr_item.AWADDR  = vif.mon_cb.AWADDR;
                wr_item.AWLEN   = vif.mon_cb.AWLEN;
                wr_item.AWSIZE  = vif.mon_cb.AWSIZE;

                // 2. Wait for Write Data Handshake
                @(vif.mon_cb iff (vif.mon_cb.WVALID && vif.mon_cb.WREADY));
                wr_item.WDATA = vif.mon_cb.WDATA;
                wr_item.WLAST = vif.mon_cb.WLAST;
                
                // 3. Wait for Write Response Handshake
                @(vif.mon_cb iff (vif.mon_cb.BVALID && vif.mon_cb.BREADY));
                wr_item.BRESP = vif.mon_cb.BRESP;
                
                // 4. Broadcast
                mon_ap.write(wr_item);
            end

            // ----------------------------------------------------
            // THREAD 2: Monitor Read Transactions
            // ----------------------------------------------------
            forever begin
                rd_item = axi4_seq_item::type_id::create("rd_item");
                // 1. Wait for Read Address Handshake
                @(vif.mon_cb iff (vif.mon_cb.ARVALID && vif.mon_cb.ARREADY));
                rd_item.ARVALID = vif.mon_cb.ARVALID; 
                rd_item.ARREADY = vif.mon_cb.ARREADY; 
                rd_item.ARADDR  = vif.mon_cb.ARADDR;
                rd_item.ARLEN   = vif.mon_cb.ARLEN;
                rd_item.ARSIZE  = vif.mon_cb.ARSIZE;
                
                // 2. Wait for Read Data Handshake (Checking RLAST for burst completion)
                @(vif.mon_cb iff (vif.mon_cb.RVALID && vif.mon_cb.RREADY && vif.mon_cb.RLAST));
                rd_item.RDATA = vif.mon_cb.RDATA;
                rd_item.RLAST = vif.mon_cb.RLAST;
                rd_item.RRESP = vif.mon_cb.RRESP;
                
                // 3. Broadcast
                mon_ap.write(rd_item);

            end
            // ------------------------
            // THREAD 3: RESET Transactions
            forever begin
                rstn_item = axi4_seq_item::type_id::create("rstn_item");
                @(negedge vif.ARESETn);
                #1step;
                    rstn_item.ARESETn= vif.ARESETn;
                    rstn_item.AWREADY= vif.AWREADY;
                    rstn_item.WREADY= vif.WREADY;
                    rstn_item.BVALID= vif.BVALID;
                    rstn_item.BRESP= vif.BRESP;
                    rstn_item.ARREADY= vif.ARREADY;
                    rstn_item.RVALID= vif.RVALID;
                    rstn_item.RRESP= vif.RRESP;
                    rstn_item.RDATA= vif.RDATA;
                    rstn_item.RLAST= vif.RLAST;
                    mon_ap.write(rstn_item);
            end                        
        join
    endtask

endclass
