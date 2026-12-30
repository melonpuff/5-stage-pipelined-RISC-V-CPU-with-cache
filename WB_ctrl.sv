`ifndef __WB_CTRL_SV__
`define __WB_CTRL_SV__

`include "CPU_pkg.sv"

module WB_ctrl
    import CPU_pkg::*;
(
    input   logic           W_valid,
    input   logic   [5:0]   W_rd_tag,
    input   logic           W_reg_write,
    input   csr_index_e     W_csr_windex,   // from Ctrl_MEM_WB
    input   logic           W_is_mret,      // from Ctrl_MEM_WB
    output  csr_index_e     W_csr_index,    // to CSR: CSR_NONE = no write this cycle
    output  logic           W_mret,         // to CSR: MRET retires this cycle
    output  logic           W_instret_inc,
    output  logic           W_rf_we_F,
    output  logic   [4:0]   W_rd_idx,
    output  logic           W_rf_we_I
);

// flushed / bubble instructions (W_valid = 0) must not write CSR
assign  W_csr_index = W_valid ? W_csr_windex : CSR_NONE;
assign  W_mret      = W_valid & W_is_mret;

assign  W_instret_inc = (W_valid)? 1'b1: 1'b0;

always_comb begin
    W_rf_we_I   =   1'b0;
    W_rf_we_F   =   1'b0;
    W_rd_idx    =   5'b0;
    if(W_valid & W_reg_write & (W_rd_tag[5] == 0)) begin
        W_rf_we_I   =   1'b1;
        W_rd_idx    =   W_rd_tag[4:0];
    end
    else if(W_valid & W_reg_write & (W_rd_tag[5] == 1)) begin
        W_rf_we_F   =   1'b1;
        W_rd_idx    =   W_rd_tag[4:0];
    end
end

endmodule

`endif
