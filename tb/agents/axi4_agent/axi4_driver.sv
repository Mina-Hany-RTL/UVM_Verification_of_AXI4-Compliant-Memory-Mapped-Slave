import uvm_pkg::*;
`include "uvm_macros.svh"

class axi4_driver extends uvm_driver #(axi4_seq_item);

    `uvm_component_utils(axi4_driver);

    virtual axi4_if vif;
    axi4_seq_item axi4_item;

    function new (string name="axi4_driver",uvm_component parent=null);
        super.new(name,parent);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        
        
        forever begin
            seq_item_port.get_next_item(axi4_item);
            
            // 2. Handle Reset
            if (axi4_item.ARESETn == 1'b0) begin
                @(negedge vif.ACLK);
                vif.ARESETn = 1'b0;
                seq_item_port.item_done();
                continue; 
            end
            
            vif.ARESETn = 1'b1;

            // 3. Drive Write and Read channels concurrently on NEGEDGE
            fork
                // ==========================================
                // WRITE CHANNEL THREAD
                // ==========================================
                // A. Write Address Phase
                if (axi4_item.AWVALID) begin
                    @(vif.drv_cb);
                    vif.drv_cb.AWADDR  <= axi4_item.AWADDR;
                    vif.drv_cb.AWLEN   <= axi4_item.AWLEN;
                    vif.drv_cb.AWSIZE  <= axi4_item.AWSIZE;
                    vif.drv_cb.AWVALID <= 1'b1;
                    
                    @(vif.drv_cb iff vif.drv_cb.AWREADY);
                    vif.drv_cb.AWVALID <= 1'b0; 
                    
                    // B. Write Data Phase
                    vif.drv_cb.WDATA   <= axi4_item.WDATA;
                    vif.drv_cb.WLAST   <= axi4_item.WLAST;
                    vif.drv_cb.WVALID  <= 1'b1;
                    
                    @(vif.drv_cb iff vif.drv_cb.WREADY);
                    vif.drv_cb.WVALID  <= 1'b0; 
                    vif.drv_cb.WLAST   <= 1'b0;
                    
                    // C. Write Response Phase
                    vif.drv_cb.BREADY  <= axi4_item.BREADY;
                    
                    @(vif.drv_cb iff vif.drv_cb.BVALID);
                    vif.drv_cb.BREADY  <= 1'b0; 
                end
                // ==========================================
                // READ CHANNEL THREAD
                // ==========================================
                if (axi4_item.ARVALID) begin
                    // A. Read Address Phase
                    @(vif.drv_cb);
                    vif.drv_cb.ARADDR  <= axi4_item.ARADDR;
                    vif.drv_cb.ARLEN   <= axi4_item.ARLEN;
                    vif.drv_cb.ARSIZE  <= axi4_item.ARSIZE;
                    vif.drv_cb.ARVALID <= 1'b1;
                    
                    // Hold until DUT asserts ARREADY
                    @(vif.drv_cb iff vif.drv_cb.ARREADY);
                    vif.drv_cb.ARVALID <= 1'b0; // Drop ARVALID
                    
                    // B. Read Data Phase
                    @(vif.drv_cb);
                    vif.drv_cb.RREADY  <= axi4_item.RREADY;
                    
                    // Wait for valid data and check for the last beat
                    @(vif.drv_cb iff (vif.drv_cb.RVALID && vif.drv_cb.RLAST));
                    vif.drv_cb.RREADY  <= 1'b0;
                end
            join
            
            seq_item_port.item_done();
        end
    endtask
endclass