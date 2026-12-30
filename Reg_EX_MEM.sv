`ifndef __REG_EX_MEM_SV__
`define __REG_EX_MEM_SV__

module Reg_EX_MEM (
    input   logic   clk,
    input   logic   rst,
    input   logic   ex_mem_we,
    input   logic   [31:0]  E_csr_new_data,
    
    input   logic   [31:0]  E_ex_result,
    input   logic   [31:0]  E_rs2_fwd,
    output  logic   [31:0]  M_ex_result,
    output  logic   [31:0]  M_rs2_fwd,
    output  logic   [31:0]  M_csr_new_data
);

always_ff @(posedge clk) begin
    if(rst) begin
        M_ex_result <=  32'b0;
        M_rs2_fwd   <=  32'b0;
        M_csr_new_data <= 32'b0;
    end
    else if(ex_mem_we) begin
        M_ex_result <=  E_ex_result;
        M_rs2_fwd   <=  E_rs2_fwd;
        M_csr_new_data <= E_csr_new_data;
    end
    else begin
        M_ex_result <=  M_ex_result;
        M_rs2_fwd   <=  M_rs2_fwd;
        M_csr_new_data <= M_csr_new_data;
    end
end
endmodule

`endif
