
`include "uvm_macros.svh"
import uvm_pkg::*;

class fifo_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(fifo_scoreboard)

    uvm_analysis_imp #(fifo_transaction, fifo_scoreboard) analysis_export;

    bit [7:0] expected_queue[$];
    bit [7:0] expected_data;

    // Constructor
    function new(string name = "fifo_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
        analysis_export = new("analysis_export", this);
    endfunction

    // Receive transactions from monitor
    function void write(fifo_transaction tr);

        // Check READ operation
        if (tr.rd_en) begin

            if (expected_queue.size() == 0) begin

                `uvm_error("SCOREBOARD",
                    "Read detected but expected queue is empty")

            end
            else begin

                expected_data = expected_queue.pop_front();

                if (tr.data == expected_data) begin

                    `uvm_info("SCOREBOARD",
                        $sformatf("PASS: Expected = %0d, Actual = %0d",
                        expected_data, tr.data), UVM_MEDIUM)

                end
                else begin

                    `uvm_error("SCOREBOARD",
                        $sformatf("FAIL: Expected = %0d, Actual = %0d",
                        expected_data, tr.data))

                end
            end
        end

        // Store WRITE operation
        if (tr.wr_en) begin

            expected_queue.push_back(tr.data);

            `uvm_info("SCOREBOARD",
                $sformatf("WRITE: Data = %0d", tr.data), UVM_MEDIUM)

        end

    endfunction

endclass
