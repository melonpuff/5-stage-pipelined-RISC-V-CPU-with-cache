// Instruction cache: read-only hw3_cache_core.
// Re-created wrapper; the original was provided by the TA.

module hw3_icache (
    input  logic            clk,
    input  logic            rst,

    // CPU side
    input  logic            cpu_req,
    input  logic [31:0]     cpu_addr,
    output logic            cpu_valid,
    output logic [31:0]     cpu_rdata,

    // Memory side
    output logic            mem_req,
    output logic [31:0]     mem_addr,
    input  logic            mem_busy,
    input  logic            mem_rsp,
    input  logic            mem_error,
    input  logic [31:0]     mem_rdata
);

hw3_cache_core #(.READ_ONLY(1)) u_core (
    .clk        (clk),
    .rst        (rst),
    .cpu_req    (cpu_req),
    .cpu_web    (1'b1),             // always read
    .cpu_addr   (cpu_addr),
    .cpu_wdata  (32'b0),
    .cpu_bit_en (32'hFFFF_FFFF),    // active low: no byte written
    .cpu_valid  (cpu_valid),
    .cpu_rdata  (cpu_rdata),
    .mem_busy   (mem_busy),
    .mem_rsp    (mem_rsp),
    .mem_error  (mem_error),
    .mem_rdata  (mem_rdata),
    .mem_req    (mem_req),
    .mem_write  (),
    .mem_addr   (mem_addr),
    .mem_wdata  (),
    .mem_wstrb  ()
);

endmodule
