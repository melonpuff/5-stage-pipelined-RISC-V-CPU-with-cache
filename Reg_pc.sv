`ifndef __REG_PC_SV__
`define __REG_PC_SV__

`include "CPU_pkg.sv"

module Reg_pc(
    input   logic   clk,
    input   logic   rst,
    
    input   logic   pc_we,

    input   logic   [31:0]  F_pc_next,
    output  logic   [31:0]  F_pc

);

always_ff @(posedge clk) begin
    if(rst)         F_pc <= CPU_pkg::RESET_PC;
    else if (pc_we) F_pc <= F_pc_next;

end

endmodule

`endif
