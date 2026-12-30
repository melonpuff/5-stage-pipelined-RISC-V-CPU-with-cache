// Cache storage on the TA SRAMs: data 64 x 32-bit, tag 16 x 24-bit.
// Needs data_array_wrapper / tag_array_wrapper from the TA environment (sim/).
// CEB / WEB / BWEB are active low.

module hw3_cache_storage (
    input  logic            clk,
    input  logic            rst,

    // Data array
    input  logic            data_en,
    input  logic            data_we,
    input  logic [5:0]      data_addr,
    input  logic [31:0]     data_wdata,
    output logic [31:0]     data_rdata,

    // Tag array
    input  logic            tag_en,
    input  logic            tag_we,
    input  logic [3:0]      tag_addr,
    input  logic [23:0]     tag_wdata,
    output logic [23:0]     tag_rdata
);

// Write hits are merged in the datapath, so every write is a full word.
data_array_wrapper u_data_array (
    .CLK    (clk),
    .RST    (rst),
    .CEB    (~data_en),
    .WEB    (~data_we),
    .BWEB   (32'b0),
    .A      (data_addr),
    .DI     (data_wdata),
    .DO     (data_rdata)
);

tag_array_wrapper u_tag_array (
    .CLK    (clk),
    .RST    (rst),
    .CEB    (~tag_en),
    .WEB    (~tag_we),
    .BWEB   (24'b0),
    .A      (tag_addr),
    .DI     (tag_wdata),
    .DO     (tag_rdata)
);

endmodule
