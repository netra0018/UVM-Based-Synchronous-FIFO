
module sync_fifo_tb;

    logic clk;
    logic rst;
    logic wr_en;
    logic rd_en;
    logic [7:0] data_in;
    logic [7:0] data_out;
    logic full;
    logic empty;

    // Scoreboard storage
    logic [7:0] expected_queue[$];
    logic [7:0] expected_data;
    logic read_accepted;
    logic write_accepted;

    // Connect testbench to FIFO design
    sync_fifo dut (
        .clk     (clk),
        .rst     (rst),
        .wr_en   (wr_en),
        .rd_en   (rd_en),
        .data_in (data_in),
        .data_out(data_out),
        .full    (full),
        .empty   (empty)
    );

    // SELF-CHECKING SCOREBOARD
    always @(posedge clk) begin
        if (rst) begin
            expected_queue.delete();
        end
        else begin
            write_accepted = wr_en && !full;
            read_accepted  = rd_en && !empty;

            // Check read data
            if (read_accepted) begin
                if (expected_queue.size() == 0) begin
                    $display("SCOREBOARD ERROR: Expected queue is empty");
                end
                else begin
                    expected_data = expected_queue.pop_front();

                    #1;

                    if (data_out !== expected_data)
                        $display("SCOREBOARD FAIL: Expected %0d, Got %0d",
                                 expected_data, data_out);
                    else
                        $display("SCOREBOARD PASS: Data = %0d", data_out);
                end
            end

            // Store accepted write data
            if (write_accepted) begin
                expected_queue.push_back(data_in);
            end
        end
    end

    // Generate clock
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // MAIN TEST SEQUENCE
    initial begin
        $dumpfile("fifo.vcd");
        $dumpvars(0, sync_fifo_tb);

        // Initialize signals
        rst = 1'b1;
        wr_en = 1'b0;
        rd_en = 1'b0;
        data_in = 8'd0;

        // Apply reset
        #20;
        rst = 1'b0;
        #1;

        if (empty !== 1'b1)
            $display("FAIL: FIFO should be empty after reset");
        else
            $display("PASS: FIFO is empty after reset");

        // Write eight values into FIFO
        @(negedge clk); wr_en = 1'b1; data_in = 8'd10;
        @(negedge clk); data_in = 8'd20;
        @(negedge clk); data_in = 8'd30;
        @(negedge clk); data_in = 8'd40;
        @(negedge clk); data_in = 8'd50;
        @(negedge clk); data_in = 8'd60;
        @(negedge clk); data_in = 8'd70;
        @(negedge clk); data_in = 8'd80;

        @(negedge clk);
        wr_en = 1'b0;
        #1;

        if (full !== 1'b1)
            $display("FAIL: FIFO should be full after 8 writes");
        else
            $display("PASS: FIFO is full after 8 writes");

        // Try writing one more value while full
        @(negedge clk);
        wr_en = 1'b1;
        data_in = 8'd90;

        @(negedge clk);
        wr_en = 1'b0;
        #1;

        if (full !== 1'b1)
            $display("FAIL: FIFO full flag changed unexpectedly");
        else
            $display("PASS: FIFO remains full after extra write");

        // Read all eight values
        $display("Starting FIFO read test");

        @(negedge clk);
        rd_en = 1'b1;

        for (int i = 1; i <= 8; i = i + 1) begin
            @(posedge clk);
            #1;

            if (data_out !== i * 10)
                $display("FAIL: Expected %0d, got %0d",
                         i * 10, data_out);
            else
                $display("PASS: Read data = %0d", data_out);
        end

        // Stop reading
        @(negedge clk);
        rd_en = 1'b0;
        #1;

        if (empty !== 1'b1)
            $display("FAIL: FIFO should be empty after all reads");
        else
            $display("PASS: FIFO is empty after all reads");

        // Try reading from empty FIFO
        @(negedge clk);
        rd_en = 1'b1;

        @(posedge clk);
        #1;

        if (empty !== 1'b1)
            $display("FAIL: Empty flag changed after extra read");
        else
            $display("PASS: FIFO remains empty after extra read");

        @(negedge clk);
        rd_en = 1'b0;

        // SIMULTANEOUS READ AND WRITE TEST
        $display("Starting simultaneous read/write test");

        // Write 10
        @(negedge clk);
        wr_en = 1'b1;
        data_in = 8'd10;

        // Write 20
        @(negedge clk);
        data_in = 8'd20;

        // Read 10 and write 30
        @(negedge clk);
        rd_en = 1'b1;
        data_in = 8'd30;

        @(posedge clk);
        #1;

        if (data_out !== 8'd10)
            $display("FAIL: Expected 10 during simultaneous operation");
        else
            $display("PASS: Simultaneous operation read 10");

        // Stop writing
        @(negedge clk);
        wr_en = 1'b0;

        // Read 20
        @(posedge clk);
        #1;

        if (data_out !== 8'd20)
            $display("FAIL: Expected 20, got %0d", data_out);
        else
            $display("PASS: Read data = 20");

        // Read 30
        @(posedge clk);
        #1;

        if (data_out !== 8'd30)
            $display("FAIL: Expected 30, got %0d", data_out);
        else
            $display("PASS: Read data = 30");

        @(negedge clk);
        rd_en = 1'b0;
        #1;

        if (empty !== 1'b1)
            $display("FAIL: FIFO should be empty after simultaneous test");
        else
            $display("PASS: FIFO is empty after simultaneous test");

        #10;

        // SIMULTANEOUS READ AND WRITE WHEN FIFO IS EMPTY
        $display("Starting EMPTY boundary test");

        @(negedge clk);
        wr_en = 1'b1;
        rd_en = 1'b1;
        data_in = 8'd99;

        @(posedge clk);
        #1;

        if (empty !== 1'b0)
            $display("FAIL: FIFO should not be empty");
        else
            $display("PASS: Write accepted when FIFO was empty");

        @(negedge clk);
        wr_en = 1'b0;
        rd_en = 1'b1;

        @(posedge clk);
        #1;

        if (data_out !== 8'd99)
            $display("FAIL: Expected 99, got %0d", data_out);
        else
            $display("PASS: Read data = 99");

        if (empty !== 1'b1)
            $display("FAIL: FIFO should be empty after reading 99");
        else
            $display("PASS: FIFO is empty again");

        @(negedge clk);
        rd_en = 1'b0;

        // SIMULTANEOUS READ AND WRITE WHEN FIFO IS FULL
        $display("Starting FULL boundary test");

        @(negedge clk);
        wr_en = 1'b1;
        rd_en = 1'b0;
        data_in = 8'd10;

        for (int i = 2; i <= 8; i = i + 1) begin
            @(negedge clk);
            data_in = i * 10;
        end

        @(negedge clk);
        wr_en = 1'b0;

        if (full !== 1'b1)
            $display("FAIL: FIFO should be full");
        else
            $display("PASS: FIFO is full");

        // Simultaneous read and write while full
        @(negedge clk);
        wr_en = 1'b1;
        rd_en = 1'b1;
        data_in = 8'd90;

        @(posedge clk);
        #1;

        if (full !== 1'b0)
            $display("FAIL: FIFO should no longer be full");
        else
            $display("PASS: Read accepted while FIFO was full");

        if (data_out !== 8'd10)
            $display("FAIL: Expected 10, got %0d", data_out);
        else
            $display("PASS: Read data = 10");

        // Stop both operations
        @(negedge clk);
        wr_en = 1'b0;
        rd_en = 1'b0;

        // VERIFY REMAINING FIFO DATA
        $display("Starting FIFO data integrity test");

        @(negedge clk);
        rd_en = 1'b1;

        for (int i = 2; i <= 8; i = i + 1) begin
            @(posedge clk);
            #1;

            if (data_out !== i * 10)
                $display("FAIL: Expected %0d, got %0d",
                         i * 10, data_out);
            else
                $display("PASS: Read data = %0d", data_out);
        end

        @(negedge clk);
        rd_en = 1'b0;
        #1;

        if (empty !== 1'b1)
            $display("FAIL: FIFO should be empty");
        else
            $display("PASS: FIFO is empty after data integrity test");

        // PHASE 3: POINTER WRAP-AROUND TEST
        $display("Starting pointer wrap-around test");

        @(negedge clk);
        wr_en = 1'b1;
        data_in = 8'd101;

        for (int i = 1; i < 8; i = i + 1) begin
            @(negedge clk);
            data_in = 101 + i;
        end

        @(negedge clk);
        wr_en = 1'b0;
        #1;

        if (full !== 1'b1)
            $display("FAIL: FIFO should be full after 8 writes");
        else
            $display("PASS: Pointer wrap-around write test");

        // Read and verify all eight values
        @(negedge clk);
        rd_en = 1'b1;

        for (int i = 0; i < 8; i = i + 1) begin
            @(posedge clk);
            #1;

            if (data_out !== (101 + i))
                $display("FAIL: Expected %0d, got %0d",
                         101 + i, data_out);
            else
                $display("PASS: Read data = %0d", data_out);
        end

        @(negedge clk);
        rd_en = 1'b0;
        #1;

        if (empty !== 1'b1)
            $display("FAIL: FIFO should be empty after wrap-around test");
        else
            $display("PASS: Pointer wrap-around read test");

        // PHASE 3: RESET DURING ACTIVE OPERATION
        $display("Starting reset during active operation test");

        @(negedge clk);
        wr_en = 1'b1;
        data_in = 8'd11;

        @(negedge clk);
        data_in = 8'd22;

        @(negedge clk);
        data_in = 8'd33;

        @(negedge clk);
        wr_en = 1'b0;
        rst = 1'b1;

        @(posedge clk);
        #1;

        if (empty !== 1'b1)
            $display("FAIL: FIFO should be empty after reset");
        else
            $display("PASS: FIFO reset to empty");

        if (full !== 1'b0)
            $display("FAIL: FIFO should not be full after reset");
        else
            $display("PASS: FIFO full flag cleared");

        if (data_out !== 8'd0)
            $display("FAIL: data_out should be zero after reset");
        else
            $display("PASS: data_out cleared after reset");

        @(negedge clk);
        rst = 1'b0;

        $display("Reset during active operation test completed");

        // PHASE 3: SINGLE ITEM SIMULTANEOUS TEST
        $display("Starting single-item boundary test");

        @(negedge clk);
        wr_en = 1'b1;
        rd_en = 1'b0;
        data_in = 8'd55;

        // Read 55 and write 66 in the same cycle
        @(negedge clk);
        rd_en = 1'b1;
        data_in = 8'd66;

        @(posedge clk);
        #1;

        if (data_out !== 8'd55)
            $display("FAIL: Expected 55, got %0d", data_out);
        else
            $display("PASS: Read old data = 55");

        if (empty !== 1'b0)
            $display("FAIL: FIFO should contain one item");
        else
            $display("PASS: FIFO still contains one item");

        // Read the newly written value
        @(negedge clk);
        wr_en = 1'b0;

        @(posedge clk);
        #1;

        if (data_out !== 8'd66)
            $display("FAIL: Expected 66, got %0d", data_out);
        else
            $display("PASS: Read new data = 66");

        if (empty !== 1'b1)
            $display("FAIL: FIFO should be empty");
        else
            $display("PASS: FIFO is empty after reading");

        @(negedge clk);
        rd_en = 1'b0;

        $display("Single-item boundary test completed");

        // PHASE 3: RANDOM TESTING
        $display("Starting random testing");

        for (int i = 0; i < 100; i = i + 1) begin
            @(negedge clk);

            wr_en = $urandom_range(0, 1);
            rd_en = $urandom_range(0, 1);
            data_in = $urandom_range(0, 255);
        end

        // Allow final random operation to execute
        @(posedge clk);
        #1;

        @(negedge clk);
        wr_en = 1'b0;
        rd_en = 1'b0;

                $display("Random testing completed");

                // FINAL DRAIN TEST
        $display("Starting final drain test");

        @(negedge clk);
        wr_en = 1'b0;
        rd_en = 1'b1;

        while (!empty) begin
            @(negedge clk);
        end

        rd_en = 1'b0;

        // Check scoreboard queue
        if (expected_queue.size() == 0)
            $display("PASS: Scoreboard queue is empty");
        else
            $display("FAIL: Scoreboard still contains %0d items",
                     expected_queue.size());

        $display("Final drain test completed");
        $display("FIFO TEST COMPLETED");
        $finish;
    end

endmodule
