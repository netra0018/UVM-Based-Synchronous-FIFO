
`include "uvm_macros.svh"
import uvm_pkg::*;

class fifo_sequence extends uvm_sequence #(fifo_transaction);

    `uvm_object_utils(fifo_sequence)

    function new(string name = "fifo_sequence");
        super.new(name);
    endfunction

    task body();

        fifo_transaction tr;

        repeat (10) begin

            // WRITE operation
            tr = fifo_transaction::type_id::create("write_tr");

            start_item(tr);

            if (!tr.randomize() with {
                wr_en == 1;
                rd_en == 0;
            })
                `uvm_error("SEQ", "Write randomization failed")

            finish_item(tr);

            // READ operation
            tr = fifo_transaction::type_id::create("read_tr");

            start_item(tr);

            if (!tr.randomize() with {
                wr_en == 0;
                rd_en == 1;
            })
                `uvm_error("SEQ", "Read randomization failed")

            finish_item(tr);

        end

    endtask

endclass
