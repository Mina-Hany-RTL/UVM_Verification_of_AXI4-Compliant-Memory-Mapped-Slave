import uvm_pkg::*;
`include "uvm_macros.svh"
class mem_coverage extends uvm_component;

    `uvm_component_utils(mem_coverage);
    uvm_analysis_export #(mem_seq_item) cov_export;
    uvm_tlm_analysis_fifo #(mem_seq_item) cov_fifo;
    mem_seq_item cov_item;

    covergroup g1;

        reset: coverpoint cov_item.rst_n;

        enable: coverpoint cov_item.mem_en iff (cov_item.rst_n){
            bins enabled={1};
            bins disabled={0};
        }

        write_read: coverpoint cov_item.mem_we iff (cov_item.rst_n && cov_item.mem_en){
            bins write_op={1};
            bins read_op={0};
        }
        address: coverpoint cov_item.mem_addr iff (cov_item.rst_n && cov_item.mem_en){
            bins first_add={0};
            bins last_add={1023};
            bins others={[1:1022]};
        }
        write_data: coverpoint cov_item.mem_wdata iff(cov_item.rst_n && cov_item.mem_en && cov_item.mem_we){
            bins all_zeros={0};
            bins all_ones={32'hFFFF_FFFF};
            bins others= default;
        }
        cross_op_addr: cross write_read, address{
            // --- Custom names for Write Operations ---
            bins write_first = binsof(write_read.write_op) && binsof(address.first_add);
            bins write_last  = binsof(write_read.write_op) && binsof(address.last_add);
            bins write_other = binsof(write_read.write_op) && binsof(address.others);

            // --- Custom names for Read Operations ---
            bins read_first  = binsof(write_read.read_op)  && binsof(address.first_add);
            bins read_last   = binsof(write_read.read_op)  && binsof(address.last_add);
            bins read_other  = binsof(write_read.read_op)  && binsof(address.others);

        }

    endgroup

    function new(string name="mem_coverage",uvm_component parent=null);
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