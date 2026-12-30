module hw3_cache_core_datapath (
    input   logic   clk, rst,

    // CPU side
    input   logic           cpu_web,
    input   logic   [31:0]  cpu_addr,
    input   logic   [31:0]  cpu_wdata,
    input   logic   [31:0]  cpu_bit_en,
    output  logic   [31:0]  cpu_rdata,

    // Memory side
    input   logic   [31:0]  mem_rdata,
    output  logic   [31:0]  mem_addr,
    output  logic   [31:0]  mem_wdata,
    output  logic   [3:0]   mem_wstrb,

    // control signal
    input   logic   data_en,
    input   logic   data_we,
    input   logic   tag_en,
    input   logic   tag_we,
    input   logic   valid_update,

    input   logic   [1:0]   data_addr_sel,
    input   logic   [1:0]   data_wdata_sel,

    input   logic   tag_addr_sel,

    input   logic   req_update,
    input   logic   count_clear,
    input   logic   count_incr,
    input   logic   mem_write,

    // output to control
    output  logic           req_web,
    output  logic           hit,
    output  logic   [1:0]   word_count
);

    logic   [31:0]  req_addr;
    logic   [31:0]  req_wdata;
    logic   [31:0]  req_bit_en;

    logic   [15:0]  valid;

    logic   [5:0]   data_addr;
    logic   [3:0]   tag_addr;
    logic   [31:0]  data_wdata;
    logic   [23:0]  tag_wdata;
    logic   [31:0]  data_rdata;
    logic   [23:0]  tag_rdata;
    logic   [31:0]  merged_wdata;

    logic   [23:0]  req_tag;
    logic   [3:0]   req_index;

    assign req_tag   = req_addr[31:8];
    assign req_index = req_addr[7:4];

    assign hit = valid[req_index] & (tag_rdata == req_tag);

    assign cpu_rdata = data_rdata;

    // memory side
    assign mem_wstrb = ~{req_bit_en[24], req_bit_en[16], req_bit_en[8], req_bit_en[0]};
    assign mem_addr  = mem_write ? {req_addr[31:2], 2'b00}
                                 : {req_addr[31:4], word_count, 2'b00};
    assign mem_wdata = req_wdata;

    // write hit: merge new bytes into the old word (bit_en is active low)
    assign merged_wdata = (req_wdata & ~req_bit_en) | (data_rdata & req_bit_en);

    always_comb begin
        case (data_addr_sel)
            2'd0:    data_addr = cpu_addr[7:2];               // lookup read
            2'd1:    data_addr = {req_index, word_count};     // refill
            default: data_addr = req_addr[7:2];               // write hit, read back
        endcase

        data_wdata = (data_wdata_sel == 2'd1) ? mem_rdata : merged_wdata;

        tag_addr   = tag_addr_sel ? req_index : cpu_addr[7:4];
        tag_wdata  = req_tag;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            req_web    <= 1'b1;
            req_addr   <= 32'b0;
            req_wdata  <= 32'b0;
            req_bit_en <= 32'hFFFF_FFFF;
            valid      <= 16'b0;
            word_count <= 2'b0;
        end
        else begin
            if (req_update) begin
                req_web    <= cpu_web;
                req_addr   <= cpu_addr;
                req_wdata  <= cpu_wdata;
                req_bit_en <= cpu_bit_en;
            end

            if (count_clear)     word_count <= 2'b0;
            else if (count_incr) word_count <= word_count + 2'd1;

            if (valid_update) valid[req_index] <= 1'b1;
        end
    end

    hw3_cache_storage storage (
        .clk        (clk),
        .rst        (rst),
        .data_en    (data_en),
        .data_we    (data_we),
        .data_addr  (data_addr),
        .data_wdata (data_wdata),
        .data_rdata (data_rdata),
        .tag_en     (tag_en),
        .tag_we     (tag_we),
        .tag_addr   (tag_addr),
        .tag_wdata  (tag_wdata),
        .tag_rdata  (tag_rdata)
    );

endmodule
