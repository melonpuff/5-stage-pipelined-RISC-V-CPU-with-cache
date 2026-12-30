`ifndef __FORWARD_UNIT_SV__
`define __FORWARD_UNIT_SV__

`include "CPU_pkg.sv"

module  Forward_unit
    import CPU_pkg::*;
(
    input   logic   [5:0]   D_rs1_tag,
    input   logic   [5:0]   D_rs2_tag,
    input   logic   [5:0]   E_rs1_tag,
    input   logic   [5:0]   E_rs2_tag,
    input   logic           M_valid,
    input   logic           M_reg_write,
    input   logic           M_mem_read,
    input   logic   [5:0]   M_rd_tag,
    input   logic           W_valid,
    input   logic           W_reg_write,
    input   logic   [5:0]   W_rd_tag,
    output  fwd_sel_e       E_rs1_sel,
    output  fwd_sel_e       E_rs2_sel,
    output  byp_sel_e       D_rs1_sel,
    output  byp_sel_e       D_rs2_sel
);

// 3 fowarding cases
logic   fwd_case_EX_WB_rs1;
logic   fwd_case_EX_WB_rs2;
logic   fwd_case_ID_WB_rs1;
logic   fwd_case_ID_WB_rs2;
logic   fwd_case_EX_MEM_rs1;
logic   fwd_case_EX_MEM_rs2;

always_comb begin
    fwd_case_EX_WB_rs1  =   1'b0;
    fwd_case_EX_WB_rs2  =   1'b0;
    fwd_case_ID_WB_rs1  =   1'b0;
    fwd_case_ID_WB_rs2  =   1'b0;
    fwd_case_EX_MEM_rs1 =   1'b0;
    fwd_case_EX_MEM_rs2 =   1'b0;
    if (W_rd_tag != 6'b0 & W_valid & W_reg_write & (W_rd_tag == E_rs1_tag))
        fwd_case_EX_WB_rs1 = 1'b1;
    if (W_rd_tag != 6'b0 & W_valid & W_reg_write & (W_rd_tag == E_rs2_tag))
        fwd_case_EX_WB_rs2 = 1'b1;
    if (W_rd_tag != 6'b0 & W_valid & W_reg_write & (W_rd_tag == D_rs1_tag))
        fwd_case_ID_WB_rs1 = 1'b1;
    if (W_rd_tag != 6'b0 & W_valid & W_reg_write & (W_rd_tag == D_rs2_tag))
        fwd_case_ID_WB_rs2 = 1'b1;
    if (M_rd_tag != 6'b0 & M_valid & M_reg_write & ~M_mem_read & (M_rd_tag == E_rs1_tag))
        fwd_case_EX_MEM_rs1 = 1'b1;
    if (M_rd_tag != 6'b0 & M_valid & M_reg_write & ~M_mem_read & (M_rd_tag == E_rs2_tag))
        fwd_case_EX_MEM_rs2 = 1'b1;
end

always_comb begin
    E_rs1_sel   =   FWD_RS_DATA;
    E_rs2_sel   =   FWD_RS_DATA;
    D_rs1_sel   =   BYP_RF;
    D_rs2_sel   =   BYP_RF;
    if (fwd_case_EX_WB_rs1)     E_rs1_sel = FWD_W_WB_DATA;
    if (fwd_case_EX_WB_rs2)     E_rs2_sel = FWD_W_WB_DATA;
    if (fwd_case_ID_WB_rs1)     D_rs1_sel = BYP_W_WB_DATA;
    if (fwd_case_ID_WB_rs2)     D_rs2_sel = BYP_W_WB_DATA;
    if (fwd_case_EX_MEM_rs1)    E_rs1_sel = FWD_M_EX_RESULT;
    if (fwd_case_EX_MEM_rs2)    E_rs2_sel = FWD_M_EX_RESULT;
end
endmodule

`endif
