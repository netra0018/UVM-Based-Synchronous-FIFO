
`include "uvm_macros.svh"
import uvm_pkg::*;

class fifo_monitor extends uvm_monitor;

    `uvm_component_utils(fifo_monitor)

    virtual fifo_interface vif;

    uvm_analysis_port #(fifo_transaction) analysis_port;

    function new(string name = "fifo_monitor",
                 uvm_component parent = null);
        super.new(name, parent);
        analysis_port = new("analysis_port", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual fifo_interface)::get(this, "", "vif", vif))
            `uvm_fatal("MONITOR", "Virtual interface not found")
    endfunction

    task run_phase(uvm_phase phase);

        fifo_transaction tr;
        bit write_accepted;
        bit read_accepted;

        forever begin
            @(vif.monitor_cb);

            if (!vif.monitor_cb.rst) begin

                write_accepted =
                    vif.monitor_cb.wr_en && !vif.monitor_cb.full;

                read_accepted =
                    vif.monitor_cb.rd_en && !vif.monitor_cb.empty;

                // READ operation
                if (read_accepted) begin
                    #1step;

                    tr = fifo_transaction::type_id::create("read_tr");

                    tr.wr_en = 0;
                    tr.rd_en = 1;
                    tr.data  = vif.data_out;

                    analysis_port.write(tr);
                end

                // WRITE operation
                if (write_accepted) begin

                    tr = fifo_transaction::type_id::create("write_tr");

                    tr.wr_en = 1;
                    tr.rd_en = 0;
                    tr.data  = vif.monitor_cb.data_in;

                    analysis_port.write(tr);
                end

            end
        end

    endtask

endclass
