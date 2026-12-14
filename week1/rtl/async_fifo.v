
module async_fifo #(
    parameter WIDTH = 8,
    parameter DEPTH = 8
)(
    input wire wr_clk,
    input wire rd_clk,

    input wire wr_rst_n,
    input wire rd_rst_n,

    input wire wr_en,
    input wire rd_en,

    input wire [WIDTH-1:0] din,
    output reg [WIDTH-1:0] dout,

    output reg full,
    output reg empty
);

    // Address and pointer widths
    localparam ADDR_WIDTH = $clog2(DEPTH);
    localparam PTR_WIDTH  = ADDR_WIDTH + 1;

    // FIFO memory
    reg [WIDTH-1:0] mem [0:DEPTH-1];

    // Binary pointers
    reg [PTR_WIDTH-1:0] wr_bin;
    reg [PTR_WIDTH-1:0] rd_bin;

    // Gray-code pointers
    reg [PTR_WIDTH-1:0] wr_gray;
    reg [PTR_WIDTH-1:0] rd_gray;

    // Synchronizer registers
    reg [PTR_WIDTH-1:0] rd_gray_sync1;
    reg [PTR_WIDTH-1:0] rd_gray_sync2;

    reg [PTR_WIDTH-1:0] wr_gray_sync1;
    reg [PTR_WIDTH-1:0] wr_gray_sync2;

    // Next pointer values
    wire [PTR_WIDTH-1:0] wr_bin_next;
    wire [PTR_WIDTH-1:0] rd_bin_next;

    wire [PTR_WIDTH-1:0] wr_gray_next;
    wire [PTR_WIDTH-1:0] rd_gray_next;

    // Write and read operations
    wire wr_take;
    wire rd_take;

    assign wr_take = wr_en && !full;
    assign rd_take = rd_en && !empty;

    // Binary pointer increment
    assign wr_bin_next = wr_bin + wr_take;
    assign rd_bin_next = rd_bin + rd_take;

    // Binary to Gray conversion
    assign wr_gray_next =
        (wr_bin_next >> 1) ^ wr_bin_next;

    assign rd_gray_next =
        (rd_bin_next >> 1) ^ rd_bin_next;

    // Full detection
    // Invert the two most significant bits
    // of synchronized read Gray pointer

    wire [PTR_WIDTH-1:0] rd_gray_full_cmp;

    assign rd_gray_full_cmp = {
        ~rd_gray_sync2[PTR_WIDTH-1:PTR_WIDTH-2],
         rd_gray_sync2[PTR_WIDTH-3:0]
    };

    // Write domain synchronizer
    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            rd_gray_sync1 <= 0;
            rd_gray_sync2 <= 0;
        end
        else begin
            rd_gray_sync1 <= rd_gray;
            rd_gray_sync2 <= rd_gray_sync1;
        end
    end

    // Read domain synchronizer
    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            wr_gray_sync1 <= 0;
            wr_gray_sync2 <= 0;
        end
        else begin
            wr_gray_sync1 <= wr_gray;
            wr_gray_sync2 <= wr_gray_sync1;
        end
    end

    // Write pointer and memory logic
    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_bin  <= 0;
            wr_gray <= 0;
            full    <= 0;
        end
        else begin
            if (wr_take) begin
                mem[wr_bin[ADDR_WIDTH-1:0]] <= din;
            end

            wr_bin  <= wr_bin_next;
            wr_gray <= wr_gray_next;

            full <= (wr_gray_next == rd_gray_full_cmp);
        end
    end

    // Read pointer and output logic
    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_bin  <= 0;
            rd_gray <= 0;
            dout    <= 0;
            empty   <= 1;
        end
        else begin
            if (rd_take) begin
                dout <= mem[rd_bin[ADDR_WIDTH-1:0]];
            end

            rd_bin  <= rd_bin_next;
            rd_gray <= rd_gray_next;

            empty <= (rd_gray_next == wr_gray_sync2);
        end
    end

endmodule
