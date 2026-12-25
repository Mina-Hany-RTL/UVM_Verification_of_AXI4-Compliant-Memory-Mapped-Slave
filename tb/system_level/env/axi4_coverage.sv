import uvm_pkg::*;
`include "uvm_macros.svh"
class axi4_coverage extends uvm_component;

    `uvm_component_utils(axi4_coverage);
    uvm_analysis_export #(axi4_seq_item) cov_export;
    uvm_tlm_analysis_fifo #(axi4_seq_item) cov_fifo;
    axi4_seq_item cov_item;

    covergroup g1;

        reset: coverpoint cov_item.ARESETn{
            bins asserted={0};
            ignore_bins deasserted={1};
        }

        read_address: coverpoint cov_item.ARADDR {
            bins min = {0};
            bins max_valid = {16'h0FFC};
            bins others_valid = {[4:16'h0FFB]} with (item % 4 == 0); // Only aligned addresses
            bins unaligned = {[1:16'h0FFF]} with (item % 4 != 0);    // Triggers SLVERR
            bins invalid = {[16'h1000:$]};                           // Out of bounds
        }   
       
        
        read_burst_Length: coverpoint cov_item.ARLEN {
            bins no_burst={0};
            ignore_bins bursts={[1:$]};
        }
        read_size: coverpoint cov_item.ARSIZE {
            bins legal_no_of_bytes={2};
            ignore_bins illegal_no_of_bytes={[0:1],[3:$]};
        }
        
        read_data: coverpoint cov_item.RDATA{
            bins all_zeros={0};
            bins all_ones={32'hFFFF_FFFF};
            bins others= default;
        }
        read_last: coverpoint cov_item.RLAST{
            bins last={1};
            ignore_bins idle={0};
        }
        read_response: coverpoint cov_item.RRESP{
            bins okay={2'b00};
            bins error={2'b10};
            ignore_bins others={2'b01,2'b11};
        }

        write_address: coverpoint cov_item.AWADDR {
            bins min = {0};
            bins max_valid = {16'h0FFC};
            bins others_valid = {[4:16'h0FFB]} with (item % 4 == 0); // Only aligned addresses
            bins unaligned = {[1:16'h0FFF]} with (item % 4 != 0);    // Triggers SLVERR
            bins invalid = {[16'h1000:$]};                           // Out of bounds
        }

        write_burst_Length: coverpoint cov_item.AWLEN {
            bins no_burst={0};
            ignore_bins bursts={[1:$]};
        }
        write_size: coverpoint cov_item.AWSIZE {
            bins legal_no_of_bytes={2};
            ignore_bins illegal_no_of_bytes={[0:1],[3:$]};
        }
        
        write_data: coverpoint cov_item.WDATA{
            bins all_zeros={0};
            bins all_ones={32'hFFFF_FFFF};
            bins others= default;
        }
        write_last: coverpoint cov_item.WLAST{
            bins last={1};
            ignore_bins idle={0};
        }
        write_response: coverpoint cov_item.BRESP{
            bins okay={2'b00};
            bins error={2'b10};
            ignore_bins others={2'b01,2'b11};
        }

        // Write Address vs Write Response
        cross_write_addr_resp: cross write_address, write_response {
            // Valid aligned addresses expect OKAY
            bins valid_ok = !binsof(write_address.invalid) && !binsof(write_address.unaligned) && binsof(write_response.okay);
            // Both invalid and unaligned addresses expect ERROR (SLVERR)
            bins invalid_err = (binsof(write_address.invalid) || binsof(write_address.unaligned)) && binsof(write_response.error);
            // Ignore mismatched expectations
            ignore_bins valid_err = !binsof(write_address.invalid) && !binsof(write_address.unaligned) && binsof(write_response.error);
            ignore_bins invalid_ok = (binsof(write_address.invalid) || binsof(write_address.unaligned)) && binsof(write_response.okay);
        }

        // Read Address vs Read Response
        cross_read_addr_resp: cross read_address, read_response {
            bins valid_ok = !binsof(read_address.invalid) && !binsof(read_address.unaligned) && binsof(read_response.okay);
            bins invalid_err = (binsof(read_address.invalid) || binsof(read_address.unaligned)) && binsof(read_response.error);
            ignore_bins valid_err = !binsof(read_address.invalid) && !binsof(read_address.unaligned) && binsof(read_response.error);
            ignore_bins invalid_ok = (binsof(read_address.invalid) || binsof(read_address.unaligned)) && binsof(read_response.okay);
        }

        // Write Boundaries vs Data
        cross_write_boundary_data: cross write_address, write_data {
            // Only care about crossing the extremes
            bins min_zeros = binsof(write_address.min) && binsof(write_data.all_zeros);
            bins min_ones  = binsof(write_address.min) && binsof(write_data.all_ones);
            bins max_zeros = binsof(write_address.max_valid) && binsof(write_data.all_zeros);
            bins max_ones  = binsof(write_address.max_valid) && binsof(write_data.all_ones);
        }

        // Read Boundaries vs Data
        cross_read_boundary_data: cross read_address, read_data {
            // Prove we successfully read extreme data from the extreme addresses
            bins min_zeros = binsof(read_address.min) && binsof(read_data.all_zeros);
            bins min_ones  = binsof(read_address.min) && binsof(read_data.all_ones);
            bins max_zeros = binsof(read_address.max_valid) && binsof(read_data.all_zeros);
            bins max_ones  = binsof(read_address.max_valid) && binsof(read_data.all_ones); 
            ignore_bins invalid_allones= binsof(read_address.invalid) && binsof(read_data.all_ones);
            ignore_bins unaligned_allones= binsof(read_address.unaligned) && binsof(read_data.all_ones);
        }

    endgroup

    function new(string name="axi4_coverage",uvm_component parent=null);
        super.new(name,parent);
        g1=new();
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        cov_export=new("cov_export",this);
        cov_fifo=new("cov_fifo",this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        cov_export.connect(cov_fifo.analysis_export);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        forever begin
            cov_fifo.get(cov_item);
            g1.sample();       
        end
    endtask

endclass