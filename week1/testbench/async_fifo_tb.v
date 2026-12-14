
`timescale 1ns/1ps

module async_fifo_tb;

    parameter WIDTH = 8;
    parameter DEPTH = 8;

    reg wr_clk;
    reg rd_clk;

    reg wr_rst_n;
    reg rd_rst_n;

    reg wr_en;
    reg rd_en;

    reg [WIDTH-1:0] din;

    wire [WIDTH-1:0] dout;
    wire full;
    wire empty;

    integer i;
    integer errors;

    // DUT instantiation
    async_fifo #(
        .WIDTH(WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),

        .wr_rst_n(wr_rst_n),
        .rd_rst_n(rd_rst_n),

        .wr_en(wr_en),
        .rd_en(rd_en),

        .din(din),
        .dout(dout),

        .full(full),
        .empty(empty)
    );

    // Write clock: 10 ns period
    initial begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    // Read clock: 14 ns period
    initial begin
        rd_clk = 0;
        forever #7 rd_clk = ~rd_clk;
    end

    // Write task
    task write_data;
        input [WIDTH-1:0] data;
        begin
            @(negedge wr_clk);

            while (full)
                @(negedge wr_clk);

            wr_en = 1;
            din = data;

            @(posedge wr_clk);
            #1;

            wr_en = 0;
        end
    endtask

    // Read and compare task
    task read_data;
        input [WIDTH-1:0] expected;
        begin
            @(negedge rd_clk);

            while (empty)
                @(negedge rd_clk);

            rd_en = 1;

            @(posedge rd_clk);
            #1;

            if (dout === expected) begin
                $display("PASS: Expected=%h Received=%h",
                         expected, dout);
            end
            else begin
                $display("FAIL: Expected=%h Received=%h",
                         expected, dout);
                errors = errors + 1;
            end

            rd_en = 0;
        end
    endtask

    // Main test sequence
    initial begin

        wr_rst_n = 0;
        rd_rst_n = 0;

        wr_en = 0;
        rd_en = 0;
        din = 0;

        errors = 0;

     $dumpfile("week1/waveforms/async_fifo.vcd");
        $dumpvars(0, async_fifo_tb);

        // Reset
        #25;

        wr_rst_n = 1;
        rd_rst_n = 1;

        $display("\n--- ASYNC FIFO TEST STARTED ---");

        // Write 8 values
        $display("\n--- WRITING DATA ---");

        for (i = 0; i < DEPTH; i = i + 1) begin
            write_data(8'hA0 + i);
        end

        // Check full flag
        #2;

        if (full) begin
            $display("PASS: FIFO FULL detected");
        end
        else begin
            $display("FAIL: FIFO FULL not detected");
            errors = errors + 1;
        end

        // Allow read clock domain to synchronize
        repeat (3) @(posedge rd_clk);

        // Read 8 values
        $display("\n--- READING DATA ---");

        for (i = 0; i < DEPTH; i = i + 1) begin
            read_data(8'hA0 + i);
        end

        // Check empty flag
        repeat (3) @(posedge rd_clk);
        #1;

        if (empty) begin
            $display("PASS: FIFO EMPTY detected");
        end
        else begin
            $display("FAIL: FIFO EMPTY not detected");
            errors = errors + 1;
        end

        // Final result
        $display("\n--- TEST SUMMARY ---");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);

        #20;
        $finish;

    end

endmodule
