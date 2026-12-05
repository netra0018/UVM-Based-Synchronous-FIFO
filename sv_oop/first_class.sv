
class fifo_transaction;

    logic [7:0] data;
    logic wr_en;
    logic rd_en;

    // Constructor
    function new();
        data = 8'd50;
        wr_en = 1'b1;
        rd_en = 1'b0;
    endfunction
        function void display();
        $display("FIFO Data = %0d", data);
    endfunction

endclass


module test_class;

    fifo_transaction tr;

    initial begin
        tr = new();
        tr.display();

        $display("Data = %0d", tr.data);
        $display("Write Enable = %0b", tr.wr_en);
        $display("Read Enable = %0b", tr.rd_en);
    end

endmodule
