`ifndef __CTRL_EX_MEM_SV__
`define __CTRL_EX_MEM_SV__

`include "CPU_pkg.sv"

module Ctrl_EX_MEM
    import CPU_pkg::*;
(
    input   logic           clk,
    input   logic           rst,

    // from Hazard_unit
    input   logic           ex_mem_we,

    // from Ctrl_ID_EX
    input   logic           E_valid,
    input   logic   [5:0]   E_rd_tag,
    input   logic           E_reg_write,
    input   logic   [2:0]   E_funct3,
    input   logic           E_mem_read,
    input   logic           E_mem_write,
    input   wb_sel_e        E_wb_sel,
    input   csr_index_e     E_csr_windex,
    input   logic           E_is_wfi,
    input   logic           E_is_mret,

    // to DM_ctrl, Forward_unit, ST/LD_filter and Ctrl_MEM_WB
    output  logic           M_valid,
    output  logic   [5:0]   M_rd_tag,
    output  logic           M_reg_write,
    output  logic   [2:0]   M_funct3,
    output  logic           M_mem_read,
    output  logic           M_mem_write,
    output  wb_sel_e        M_wb_sel,
    output  csr_index_e     M_csr_windex,
    output  logic           M_is_wfi,
    output  logic           M_is_mret
);

always_ff@ (posedge clk) begin
    if(rst) begin
        M_valid     <=  1'b0;
        M_rd_tag    <=  6'b0;
        M_reg_write <=  1'b0;
        M_funct3    <=  3'b0;
        M_mem_read  <=  1'b0;
        M_mem_write <=  1'b0;
        M_wb_sel    <=  WB_EX_RESULT;
        M_csr_windex <= CSR_NONE;
        M_is_wfi    <=  1'b0;
        M_is_mret   <=  1'b0;
    end
    else if (ex_mem_we) begin
        // EX never stalls on its own, so EX and MEM always move together: no bubble here
        M_valid     <=  E_valid;
        M_rd_tag    <=  E_rd_tag;
        M_reg_write <=  E_reg_write;
        M_funct3    <=  E_funct3;
        M_mem_read  <=  E_mem_read;
        M_mem_write <=  E_mem_write;
        M_wb_sel    <=  E_wb_sel;
        M_csr_windex <= E_csr_windex;
        M_is_wfi    <=  E_is_wfi;
        M_is_mret   <=  E_is_mret;
    end
    // ex_mem_we = 0 (MEM stall): every field holds
end

endmodule

`endif
