`ifndef __REG_ID_EX_SV__
`define __REG_ID_EX_SV__

module Reg_ID_EX (
    input   logic           clk,
    input   logic           rst,

    // control
    input   logic           id_ex_we,        // 0 = EX stall (hold)

    // datapath
    input   logic   [31:0]  D_pc,
    input   logic   [31:0]  D_rs1_data,
    input   logic   [31:0]  D_rs2_data,
    input   logic   [31:0]  D_imm,
    input   logic   [31:0]  D_csr_data,         // CSR old value
    input   logic   [31:0]  E_rs1_fwd,      // written back during a stall
    input   logic   [31:0]  E_rs2_fwd,

    output  logic   [31:0]  E_pc,
    output  logic   [31:0]  E_rs1_data,
    output  logic   [31:0]  E_rs2_data,
    output  logic   [31:0]  E_imm,

    output  logic   [31:0]  E_csr_data
);

always_ff @(posedge clk) begin
    if (rst) begin
        E_pc        <= 32'b0;
        E_rs1_data  <= 32'b0;
        E_rs2_data  <= 32'b0;
        E_imm       <= 32'b0;
        E_csr_data  <= 32'd0;
    end
    else if (id_ex_we) begin
        E_pc        <= D_pc;
        E_rs1_data  <= D_rs1_data;
        E_rs2_data  <= D_rs2_data;
        E_imm       <= D_imm;
        E_csr_data  <= D_csr_data;
    end
    else begin
        E_rs1_data  <= E_rs1_fwd;
        E_rs2_data  <= E_rs2_fwd;
    end
end

endmodule

`endif
