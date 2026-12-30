`ifndef __REGFILE_SV__
`define __REGFILE_SV__

module Regfile (
    input   logic           clk,
    input   logic           rst,

    input   logic   [4:0]   W_rd_idx,
    input   logic           W_rf_we_I,

    input   logic   [4:0]   D_rs1_idx,
    input   logic   [4:0]   D_rs2_idx,
    input   logic   [31:0]  W_wb_data,
    output  logic   [31:0]  D_rs1_x,
    output  logic   [31:0]  D_rs2_x

);

logic   [31:0]  register_file   [31:0];

// write: ff
always_ff @(posedge clk) begin
    if (rst) begin
        for (int i = 0; i < 32; ++i) register_file[i] <= 32'b0;
    end
    else if (W_rf_we_I && W_rd_idx != 5'd0) begin    // x0 is hard-wired to 0
        register_file[W_rd_idx] <= W_wb_data;
    end
end
// read: comb 
always_comb begin
    D_rs1_x = register_file[D_rs1_idx];
    D_rs2_x = register_file[D_rs2_idx];
end

endmodule

`endif
