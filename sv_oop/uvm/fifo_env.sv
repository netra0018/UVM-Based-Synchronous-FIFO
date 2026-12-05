
`include "uvm_macros.svh"
import uvm_pkg::*;

class fifo_env extends uvm_env;

    `uvm_component_utils(fifo_env)

    fifo_driver     driver;
    fifo_monitor    monitor;
    fifo_scoreboard scoreboard;
    uvm_sequencer #(fifo_transaction) sequencer;

    function new(string name = "fifo_env",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        driver = fifo_driver::type_id::create("driver", this);
        monitor = fifo_monitor::type_id::create("monitor", this);
        scoreboard = fifo_scoreboard::type_id::create("scoreboard", this);
        sequencer = uvm_sequencer#(fifo_transaction)::type_id::create("sequencer", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        driver.seq_item_port.connect(sequencer.seq_item_export);

        monitor.analysis_port.connect(scoreboard.analysis_export);
    endfunction

endclass
