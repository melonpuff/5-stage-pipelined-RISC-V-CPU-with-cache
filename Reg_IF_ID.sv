`ifndef __REG_IF_ID_SV__
`define __REG_IF_ID_SV__

`include "CPU_pkg.sv"

module Reg_IF_ID(
    input   logic   clk,
    input   logic   rst,

    input   logic           if_id_we,       // = im_valid: load only when an instruction arrives

    input   logic   [31:0]  F_pc,
    input   logic   [31:0]  im_read_data,
    output  logic   [31:0]  D_pc,
    output  logic   [31:0]  D_inst
);
always_ff @(posedge clk) begin
    if(rst) begin
        D_pc    <=  CPU_pkg::RESET_PC;
        D_inst  <=  32'h0000_0013;      // NOP (addi x0, x0, 0)
    end
    else if (if_id_we) begin
        D_pc    <=  F_pc;
        D_inst  <=  im_read_data;
    end
end

endmodule

`endif
