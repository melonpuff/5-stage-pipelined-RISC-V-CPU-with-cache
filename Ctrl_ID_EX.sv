`ifndef __CTRL_ID_EX_SV__
`define __CTRL_ID_EX_SV__

`include "CPU_pkg.sv"

module Ctrl_ID_EX
    import CPU_pkg::*;
(
    input   logic           clk,
    input   logic           rst,

    // from Hazard_unit / Ctrl_IF_ID
    input   logic           id_ex_we,
    input   logic           D_valid,
    input   logic           D_stall,
    input   logic           jb_flush,

    // from Ctrl_decoder
    input   logic   [5:0]   D_rd_tag,
    input   logic   [5:0]   D_rs1_tag,
    input   logic   [5:0]   D_rs2_tag,
    input   logic           D_reg_write,
    input   alu_op_e        D_alu_op,
    input   alu_a_sel_e     D_alu_a_sel,
    input   alu_b_sel_e     D_alu_b_sel,
    input   ex_sel_e        D_ex_sel,
    input   logic           D_is_branch,
    input   logic           D_is_jal,
    input   logic           D_is_jalr,
    input   logic   [2:0]   D_funct3,
    input   logic           D_mem_read,
    input   logic           D_mem_write,
    input   wb_sel_e        D_wb_sel,
    input   csr_inst_e      D_csr_inst,
    input   csr_index_e     D_csr_windex,
    input   logic           D_is_wfi,
    input   logic           D_is_mret,

    // to EX, Hazard_unit, , CSR_unit, Forward_unit and Ctrl_EX_MEM
    output  logic           E_valid,
    output  logic   [5:0]   E_rd_tag,
    output  logic   [5:0]   E_rs1_tag,
    output  logic   [5:0]   E_rs2_tag,
    output  logic           E_reg_write,
    output  alu_op_e        E_alu_op,
    output  alu_a_sel_e     E_alu_a_sel,
    output  alu_b_sel_e     E_alu_b_sel,
    output  ex_sel_e        E_ex_sel,
    output  logic           E_is_branch,
    output  logic           E_is_jal,
    output  logic           E_is_jalr,
    output  logic   [2:0]   E_funct3,
    output  logic           E_mem_read,
    output  logic           E_mem_write,
    output  wb_sel_e        E_wb_sel,
    output  csr_inst_e      E_csr_inst,
    output  csr_index_e     E_csr_windex,
    output  logic           E_is_wfi,
    output  logic           E_is_mret
);

always_ff@ (posedge clk) begin
    if(rst) begin
        E_valid     <=  1'b0;
        E_rd_tag    <=  6'b0;
        E_rs1_tag   <=  6'b0;
        E_rs2_tag   <=  6'b0;
        E_reg_write <=  1'b0;
        E_alu_op    <=  ALU_ADD;
        E_alu_a_sel <=  ALU_A_PC;
        E_alu_b_sel <=  ALU_B_IMM;
        E_ex_sel    <=  EX_ALU_OUT;
        E_is_branch <=  1'b0;
        E_is_jal    <=  1'b0;
        E_is_jalr   <=  1'b0;
        E_funct3    <=  3'b0;
        E_mem_read  <=  1'b0;
        E_mem_write <=  1'b0;
        E_wb_sel    <=  WB_EX_RESULT;
        E_csr_inst  <=  CSR_INST_NONE;
        E_csr_windex <= CSR_NONE;
        E_is_wfi    <= 1'b0;
        E_is_mret   <= 1'b0;
    end
    else if (id_ex_we) begin
        // load-use: the instruction stays in ID, so EX gets a bubble
        // jb_flush: the instruction in ID is on the wrong path, so EX gets a bubble
        E_valid     <=  D_valid & (~D_stall) & (~jb_flush);
        E_rd_tag    <=  D_rd_tag;
        E_rs1_tag   <=  D_rs1_tag;
        E_rs2_tag   <=  D_rs2_tag;
        E_reg_write <=  D_reg_write;
        E_alu_op    <=  D_alu_op;
        E_alu_a_sel <=  D_alu_a_sel;
        E_alu_b_sel <=  D_alu_b_sel;
        E_ex_sel    <=  D_ex_sel;
        E_is_branch <=  D_is_branch;
        E_is_jal    <=  D_is_jal;
        E_is_jalr   <=  D_is_jalr;
        E_funct3    <=  D_funct3;
        E_mem_read  <=  D_mem_read;
        E_mem_write <=  D_mem_write;
        E_wb_sel    <=  D_wb_sel;
        E_csr_inst  <=  D_csr_inst;
        E_csr_windex <= D_csr_windex;
        E_is_wfi    <=  D_is_wfi;
        E_is_mret   <=  D_is_mret;
    end
    // id_ex_we = 0 (EX stall): every field holds
end

endmodule

`endif
