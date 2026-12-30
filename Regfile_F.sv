`ifndef __REGFILE_F_SV__
`define __REGFILE_F_SV__

module Regfile_F (
    input   logic           clk,
    input   logic           rst,

    input   logic   [4:0]   W_rd_idx,
    input   logic           W_rf_we_F,

    input   logic   [4:0]   D_rs1_idx,
    input   logic   [4:0]   D_rs2_idx,
    input   logic   [31:0]  W_wb_data,
    output  logic   [31:0]  D_rs1_f,
    output  logic   [31:0]  D_rs2_f

);

logic   [31:0]  register_file   [31:0];

// write: ff (f0 is an ordinary register, so no index-0 check)
always_ff @(posedge clk) begin
    if (rst) begin
        for (int i = 0; i < 32; ++i) register_file[i] <= 32'b0;
    end
    else if (W_rf_we_F) begin
        register_file[W_rd_idx] <= W_wb_data;
    end
end

always_comb begin
    D_rs1_f = register_file[D_rs1_idx];
    D_rs2_f = register_file[D_rs2_idx];
end

endmodule

`endif
