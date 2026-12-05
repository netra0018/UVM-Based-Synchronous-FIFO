
module fifo_tb_top;

    import uvm_pkg::*;
    import fifo_pkg::*;

    bit clk = 0;

    always #5 clk = ~clk;

    fifo_interface intf(clk);

    // FIFO DUT
    sync_fifo dut (
        .clk      (clk),
        .rst      (intf.rst),
        .wr_en    (intf.wr_en),
        .rd_en    (intf.rd_en),
        .data_in  (intf.data_in),
        .data_out (intf.data_out),
        .full     (intf.full),
        .empty    (intf.empty)
    );

    // UVM configuration
    initial begin

        intf.rst = 1;
        intf.wr_en = 0;
        intf.rd_en = 0;
        intf.data_in = 0;

        uvm_config_db#(virtual fifo_interface)::set(
            null, "*", "vif", intf
        );

        #20;
        intf.rst = 0;

        run_test("fifo_test");

    end

endmodule
