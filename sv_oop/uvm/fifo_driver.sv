
`include "uvm_macros.svh"
import uvm_pkg::*;

class fifo_driver extends uvm_driver #(fifo_transaction);

    `uvm_component_utils(fifo_driver)

    virtual fifo_interface vif;

    function new(string name = "fifo_driver",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual fifo_interface)::get(this, "", "vif", vif))
            `uvm_fatal("DRIVER", "Virtual interface not found")
    endfunction

    task run_phase(uvm_phase phase);

        fifo_transaction tr;

        forever begin
            seq_item_port.get_next_item(tr);

            @(vif.driver_cb);

            vif.driver_cb.wr_en   <= tr.wr_en;
            vif.driver_cb.rd_en   <= tr.rd_en;
            vif.driver_cb.data_in <= tr.data;

            // Wait until FIFO samples this transaction
            @(vif.driver_cb);

            seq_item_port.item_done();
        end

    endtask

endclass
