module hw3_cache_core #(parameter bit READ_ONLY = 0) (
    input   logic           clk, rst, cpu_req, cpu_web,
    input   logic   [31:0]  cpu_addr, cpu_wdata, cpu_bit_en,
    output  logic           cpu_valid,
    output  logic   [31:0]  cpu_rdata,

    input   logic           mem_busy, mem_rsp, mem_error,
    input   logic   [31:0]  mem_rdata,
    output  logic           mem_req, mem_write,
    output  logic   [31:0]  mem_addr, mem_wdata,
    output  logic   [3:0]   mem_wstrb
);

    logic           data_en, data_we;
    logic           tag_en,  tag_we;
    logic           valid_update;
    logic   [1:0]   data_addr_sel;
    logic   [1:0]   data_wdata_sel;
    logic           tag_addr_sel;
    logic           req_update;
    logic           count_clear, count_incr;

    logic           req_web;
    logic           hit;
    logic   [1:0]   word_count;

    hw3_cache_core_control #(.READ_ONLY(READ_ONLY)) ctrl (
        .clk            (clk),
        .rst            (rst),
        .cpu_req        (cpu_req),
        .cpu_valid      (cpu_valid),
        .mem_busy       (mem_busy),
        .mem_rsp        (mem_rsp),
        .mem_error      (mem_error),
        .mem_req        (mem_req),
        .mem_write      (mem_write),
        .hit            (hit),
        .req_web        (req_web),
        .word_count     (word_count),
        .data_en        (data_en),
        .data_we        (data_we),
        .tag_en         (tag_en),
        .tag_we         (tag_we),
        .valid_update   (valid_update),
        .data_addr_sel  (data_addr_sel),
        .data_wdata_sel (data_wdata_sel),
        .tag_addr_sel   (tag_addr_sel),
        .req_update     (req_update),
        .count_clear    (count_clear),
        .count_incr     (count_incr)
    );

    hw3_cache_core_datapath dp (
        .clk            (clk),
        .rst            (rst),
        .cpu_web        (cpu_web),
        .cpu_addr       (cpu_addr),
        .cpu_wdata      (cpu_wdata),
        .cpu_bit_en     (cpu_bit_en),
        .cpu_rdata      (cpu_rdata),
        .mem_rdata      (mem_rdata),
        .mem_addr       (mem_addr),
        .mem_wdata      (mem_wdata),
        .mem_wstrb      (mem_wstrb),
        .data_en        (data_en),
        .data_we        (data_we),
        .tag_en         (tag_en),
        .tag_we         (tag_we),
        .valid_update   (valid_update),
        .data_addr_sel  (data_addr_sel),
        .data_wdata_sel (data_wdata_sel),
        .tag_addr_sel   (tag_addr_sel),
        .req_update     (req_update),
        .count_clear    (count_clear),
        .count_incr     (count_incr),
        .mem_write      (mem_write),
        .req_web        (req_web),
        .hit            (hit),
        .word_count     (word_count)
    );

endmodule
