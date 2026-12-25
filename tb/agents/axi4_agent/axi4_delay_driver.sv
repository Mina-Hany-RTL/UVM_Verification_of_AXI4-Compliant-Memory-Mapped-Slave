import uvm_pkg::*;
`include "uvm_macros.svh"

class axi4_delay_driver extends axi4_driver;

    `uvm_component_utils(axi4_delay_driver);

    function new (string name="axi4_delay_driver",uvm_component parent=null);
        super.new(name,parent);
    endfunction


  task run_phase(uvm_phase phase);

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
                if (axi4_item.AWVALID) begin
                    // A. Write Address Phase
                    @(negedge vif.ACLK);
                    vif.AWADDR  = axi4_item.AWADDR;
                    vif.AWLEN   = axi4_item.AWLEN;
                    vif.AWSIZE  = axi4_item.AWSIZE;
                    vif.AWVALID = 1'b1;
                    
                    // Hold until DUT asserts AWREADY
                    @(posedge vif.ACLK iff vif.AWREADY);
                    vif.AWVALID = 1'b0; // Drop AWVALID
                    
                    // B. Write Data Phase
                    vif.WDATA   = axi4_item.WDATA;
                    vif.WLAST   = axi4_item.WLAST;
                    vif.WVALID  = 1'b1;
                    
                    // Hold until DUT asserts WREADY
                    @(posedge vif.ACLK iff vif.WREADY);
                    vif.WVALID  = 1'b0; // Drop WVALID
                    vif.WLAST   = 1'b0;
                    
                    // C. Write Response Phase
                    @(negedge vif.ACLK);
                    vif.BREADY  = axi4_item.BREADY;
                    
                    // Wait for DUT to assert BVALID
                    @( posedge vif.ACLK iff vif.BVALID);
                    vif.BREADY  = 1'b0; 
                end
                
                // ==========================================
                // READ CHANNEL THREAD
                // ==========================================
                if (axi4_item.ARVALID) begin
                    // A. Read Address Phase
                    @(negedge vif.ACLK);
                    vif.ARADDR  = axi4_item.ARADDR;
                    vif.ARLEN   = axi4_item.ARLEN;
                    vif.ARSIZE  = axi4_item.ARSIZE;
                    vif.ARVALID = 1'b1;
                    
                    // Hold until DUT asserts ARREADY
                    @(posedge vif.ACLK iff vif.ARREADY);
                    vif.ARVALID = 1'b0; // Drop ARVALID
                    
                    // B. Read Data Phase
                    @(negedge vif.ACLK);
                    vif.RREADY  = axi4_item.RREADY;
                    
                    // Wait for valid data and check for the last beat
                    @(posedge vif.ACLK iff (vif.RVALID && vif.RLAST));
                    vif.RREADY  = 1'b0;
                end
            join

            seq_item_port.item_done();
            repeat($urandom_range(1, 5)) @(negedge vif.ACLK);
        end
    endtask

endclass                    