module hw3_cache_core_control #(parameter bit READ_ONLY = 0) (
    input   logic   clk, rst,
    // CPU side
    input   logic   cpu_req,
    output  logic   cpu_valid,

    // Memory side
    input   logic   mem_busy,
    input   logic   mem_rsp,
    input   logic   mem_error,
    output  logic   mem_req,
    output  logic   mem_write,

    // from datapath
    input   logic           hit,
    input   logic           req_web,
    input   logic   [1:0]   word_count,

    // to datapath
    output  logic   data_en,
    output  logic   data_we,
    output  logic   tag_en,
    output  logic   tag_we,
    output  logic   valid_update,

    output  logic   [1:0]   data_addr_sel,   // 0: cpu_addr, 1: {req_index, word_count}, 2: req_addr
    output  logic   [1:0]   data_wdata_sel,  // 0: merged req_wdata, 1: mem_rdata

    output  logic   tag_addr_sel,            // 0: cpu_addr, 1: req_addr

    output  logic   req_update,
    output  logic   count_clear,
    output  logic   count_incr
);

typedef enum logic [2:0] {
    IDLE,
    LOOKUP,
    REFILL_REQ,
    REFILL_WAIT,
    READ_BACK,
    RESP,
    WRITE_REQ,
    WRITE_WAIT
} state_e;

state_e NS, CS;

always_ff @(posedge clk) begin
    if (rst) CS <= IDLE;
    else     CS <= NS;
end

always_comb begin
    NS             = CS;

    cpu_valid      = 1'b0;
    mem_req        = 1'b0;
    mem_write      = 1'b0;
    data_en        = 1'b0;
    data_we        = 1'b0;
    tag_en         = 1'b0;
    tag_we         = 1'b0;
    valid_update   = 1'b0;

    data_addr_sel  = 2'd2;
    data_wdata_sel = 2'd0;
    tag_addr_sel   = 1'b1;

    req_update     = 1'b0;
    count_clear    = 1'b0;
    count_incr     = 1'b0;

    case (CS)
        IDLE: begin
            if (cpu_req) begin
                req_update    = 1'b1;
                data_en       = 1'b1;
                data_addr_sel = 2'd0;
                tag_en        = 1'b1;
                tag_addr_sel  = 1'b0;
                NS            = LOOKUP;
            end
        end

        LOOKUP: begin
            if (READ_ONLY || req_web) begin
                if (hit) begin                      // read hit
                    cpu_valid = 1'b1;
                    NS        = IDLE;
                end
                else begin                          // read miss
                    count_clear = 1'b1;
                    NS          = REFILL_REQ;
                end
            end
            else begin
                if (hit) begin                      // write hit: update cache
                    data_en        = 1'b1;
                    data_we        = 1'b1;
                    data_addr_sel  = 2'd2;
                    data_wdata_sel = 2'd0;
                end
                NS = WRITE_REQ;                     // write-through (hit or miss)
            end
        end

        WRITE_REQ: begin
            if (!mem_busy) begin
                mem_req   = 1'b1;
                mem_write = 1'b1;
                NS        = WRITE_WAIT;
            end
        end

        WRITE_WAIT: begin
            mem_write = 1'b1;
            if (mem_rsp) begin
                cpu_valid = 1'b1;
                NS        = IDLE;
            end
        end

        REFILL_REQ: begin
            if (!mem_busy) begin
                mem_req = 1'b1;
                NS      = REFILL_WAIT;
            end
        end

        REFILL_WAIT: begin
            if (mem_rsp) begin
                data_en        = 1'b1;
                data_we        = 1'b1;
                data_addr_sel  = 2'd1;
                data_wdata_sel = 2'd1;
                if (word_count == 2'd3) begin       // last word of the line
                    tag_en       = 1'b1;
                    tag_we       = 1'b1;
                    valid_update = 1'b1;
                    count_clear  = 1'b1;
                    NS           = READ_BACK;
                end
                else begin
                    count_incr = 1'b1;
                    NS         = REFILL_REQ;
                end
            end
        end

        READ_BACK: begin
            data_en       = 1'b1;
            data_addr_sel = 2'd2;
            NS            = RESP;
        end

        RESP: begin
            cpu_valid = 1'b1;
            NS        = IDLE;
        end

        default: NS = IDLE;
    endcase
end

endmodule
