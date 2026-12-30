`ifndef __REG_MEM_WB_SV__
`define __REG_MEM_WB_SV__

module  Reg_MEM_WB  (
    input   logic   clk,
    input   logic   rst,
    input   logic   mem_wb_we,      // 0 = MEM stall; W_valid becomes a bubble in Ctrl_MEM_WB

    input   logic   [31:0]  M_ex_result,
    input   logic   [31:0]  M_ld_data,
    input   logic   [31:0]  M_csr_new_data,
    output  logic   [31:0]  W_ex_result,
    output  logic   [31:0]  W_ld_data,
    output  logic   [31:0]  W_csr_new_data
);

always_ff @(posedge clk) begin
    if(rst) begin
        W_ex_result <=  32'd0;
        W_ld_data   <=  32'd0;
        W_csr_new_data <= 32'd0;
    end
    else if(mem_wb_we) begin
        W_ex_result <=  M_ex_result;
        W_ld_data   <=  M_ld_data;
        W_csr_new_data <= M_csr_new_data; 
    end
    else begin
        W_ex_result <=  W_ex_result;
        W_ld_data   <=  W_ld_data;
        W_csr_new_data <= W_csr_new_data;
    end
end

endmodule

`endif
