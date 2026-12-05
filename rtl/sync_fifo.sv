
module sync_fifo (
    input  logic       clk,
    input  logic       rst,
    input  logic       wr_en,
    input  logic       rd_en,
    input  logic [7:0] data_in,
    output logic [7:0] data_out,
    output logic       full,
    output logic       empty
);

    logic [7:0] mem [0:7];
    logic [2:0] wr_ptr;
    logic [2:0] rd_ptr;
    logic [3:0] count;

    // FIFO write, read and count logic
    always_ff @(posedge clk) begin
        if (rst) begin
            wr_ptr   <= 3'd0;
            rd_ptr   <= 3'd0;
            data_out <= 8'd0;
            count    <= 4'd0;
        end
        else begin

            // WRITE operation
            if (wr_en && !full) begin
                mem[wr_ptr] <= data_in;
                wr_ptr <= wr_ptr + 1'b1;
            end

            // READ operation
            if (rd_en && !empty) begin
                data_out <= mem[rd_ptr];
                rd_ptr <= rd_ptr + 1'b1;
            end

            // Update FIFO count
if ((wr_en && !full) && !(rd_en && !empty)) begin
    count <= count + 1'b1;
end
else if ((rd_en && !empty) && !(wr_en && !full)) begin
    count <= count - 1'b1;
end
        end
    end

    // FIFO status flags
    assign empty = (count == 0);
    assign full  = (count == 8);

endmodule
