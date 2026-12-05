
interface fifo_interface(input logic clk);

    logic rst;
    logic wr_en;
    logic rd_en;
    logic [7:0] data_in;
    logic [7:0] data_out;
    logic full;
    logic empty;

    // Driver clocking block
    clocking driver_cb @(posedge clk);
        default input #1step output #1step;
        output rst, wr_en, rd_en, data_in;
        input data_out, full, empty;
    endclocking

    // Monitor clocking block
    clocking monitor_cb @(posedge clk);
        default input #1step;
        input rst, wr_en, rd_en;
        input data_in, data_out, full, empty;
    endclocking

endinterface
