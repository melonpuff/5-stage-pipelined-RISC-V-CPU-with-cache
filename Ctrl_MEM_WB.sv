`ifndef __CTRL_MEM_WB_SV__
`define __CTRL_MEM_WB_SV__

`include "CPU_pkg.sv"

module Ctrl_MEM_WB
    import CPU_pkg::*;
(
    input   logic           clk,
    input   logic           rst,

    // from Hazard_unit
    input   logic           mem_wb_we,

    // from Ctrl_EX_MEM
    input   logic           M_valid,
    input   logic   [5:0]   M_rd_tag,
    input   logic           M_reg_write,
    input   wb_sel_e        M_wb_sel,
    input   csr_index_e     M_csr_windex,
    input   logic           M_is_wfi,
    input   logic           M_is_mret,

    // to WB_ctrl, Forward_unit and WB mux
    output  logic           W_valid,
    output  logic   [5:0]   W_rd_tag,
    output  logic           W_reg_write,
    output  wb_sel_e        W_wb_sel,
    output  csr_index_e     W_csr_windex,
    output  logic           W_is_wfi,
    output  logic           W_is_mret
);

always_ff@ (posedge clk) begin
    if(rst) begin
        W_valid     <=  1'b0;
        W_rd_tag    <=  6'b0;
        W_reg_write <=  1'b0;
        W_wb_sel    <=  WB_EX_RESULT;
        W_csr_windex <= CSR_NONE;
        W_is_wfi    <=  1'b0;
        W_is_mret   <=  1'b0;
    end
    else if (mem_wb_we) begin
        W_valid     <=  M_valid;
        W_rd_tag    <=  M_rd_tag;
        W_reg_write <=  M_reg_write;
        W_wb_sel    <=  M_wb_sel;
        W_csr_windex <= M_csr_windex;
        W_is_wfi    <=  M_is_wfi;
        W_is_mret   <=  M_is_mret;
    end
    else begin
        // MEM stall: W already retired, so it becomes a bubble instead of retiring again
        W_valid     <=  1'b0;
    end
end

endmodule

`endif
