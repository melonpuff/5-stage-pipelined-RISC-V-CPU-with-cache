// Data cache: write-through, no-write-allocate hw3_cache_core.
// Re-created wrapper; the original was provided by the TA.

module hw3_dcache (
    input  logic            clk,
    input  logic            rst,

    // CPU side
    input  logic            cpu_req,
    input  logic            cpu_web,        // 0: write
    input  logic [31:0]     cpu_addr,
    input  logic [31:0]     cpu_wdata,
    input  logic [31:0]     cpu_bit_en,     // active low
    output logic            cpu_valid,
    output logic [31:0]     cpu_rdata,

    // Memory side
    output logic            mem_req,
    output logic            mem_write,
    output logic [31:0]     mem_addr,
    output logic [31:0]     mem_wdata,
    output logic [3:0]      mem_wstrb,      // active high, one bit per byte
    input  logic            mem_busy,
    input  logic            mem_rsp,
    input  logic            mem_error,
    input  logic [31:0]     mem_rdata
);

hw3_cache_core #(.READ_ONLY(0)) u_core (
    .clk        (clk),
    .rst        (rst),
    .cpu_req    (cpu_req),
    .cpu_web    (cpu_web),
    .cpu_addr   (cpu_addr),
    .cpu_wdata  (cpu_wdata),
    .cpu_bit_en (cpu_bit_en),
    .cpu_valid  (cpu_valid),
    .cpu_rdata  (cpu_rdata),
    .mem_busy   (mem_busy),
    .mem_rsp    (mem_rsp),
    .mem_error  (mem_error),
    .mem_rdata  (mem_rdata),
    .mem_req    (mem_req),
    .mem_write  (mem_write),
    .mem_addr   (mem_addr),
    .mem_wdata  (mem_wdata),
    .mem_wstrb  (mem_wstrb)
);

endmodule
