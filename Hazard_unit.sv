`ifndef __HAZARD_UNIT_SV__
`define __HAZARD_UNIT_SV__

`include "CPU_pkg.sv"

module Hazard_unit
    import CPU_pkg::*;
(
    input   logic           D_valid,
    input   logic           E_valid,
    input   logic   [5:0]   E_rd_tag,
    input   logic   [5:0]   D_rs1_tag,
    input   logic   [5:0]   D_rs2_tag,
    input   logic           E_mem_read,
    input   logic           M_stall,
    input   logic           im_valid,
    input   logic           E_jb_taken,
    input   logic           im_drop,
    input   logic           D_csr_read,
    input   logic           M_valid,
    input   logic           W_valid,
    input   csr_index_e     E_csr_windex,
    input   csr_index_e     M_csr_windex,
    input   csr_index_e     W_csr_windex,
    input   logic           wfi_hold,   // from WFI_ctrl
    input   logic           trap_enter, // from WFI_ctrl
    output  logic           mem_wb_we,
    output  logic           ex_mem_we,
    output  logic           id_ex_we,
    output  logic           D_stall,
    output  logic           if_id_we,
    output  logic           pc_we,
    output  pc_sel_e        pc_sel,
    output  logic           fetch_en,
    output  logic           jb_flush
);

// taken jump/branch in EX: the instructions fetched after it are on the wrong path
assign jb_flush = E_valid & E_jb_taken;



always_comb begin
    // default values: every stage moves on, a returning right-path instruction enters ID
    mem_wb_we   =   1'b1;
    ex_mem_we   =   1'b1;
    id_ex_we    =   1'b1;
    D_stall     =   1'b0;
    if_id_we    =   im_valid & ~im_drop & ~jb_flush & ~wfi_hold;
    pc_we       =   (im_valid & ~im_drop & ~wfi_hold) | jb_flush | trap_enter;
    pc_sel      =   PC_PLUS4;

    // hazzard 2: load-use
    if (E_valid & D_valid & E_mem_read &
        (E_rd_tag == D_rs1_tag | E_rd_tag == D_rs2_tag) & E_rd_tag != 6'b0) begin
        D_stall     =   1'b1;
        id_ex_we    =   1'b1; // ex stage get bubble
        ex_mem_we   =   1'b1;
    end
    // hazard 4: CSR read in ID, CSR write still in EX / MEM / WB
    if (D_valid & D_csr_read &
        ((E_valid & (E_csr_windex != CSR_NONE)) |
        (M_valid & (M_csr_windex != CSR_NONE)) |
        (W_valid & (W_csr_windex != CSR_NONE)))) begin
        D_stall     =   1'b1;
        id_ex_we    =   1'b1;   // EX gets bubble
        ex_mem_we   =   1'b1;
    end
    // hazzard 1: Waiting for Data memory (checked after load-use so it wins when both happen)
    if (M_stall) begin
        D_stall     =   1'b1;
        id_ex_we    =   1'b0;
        ex_mem_we   =   1'b0;
        mem_wb_we   =   1'b0;
    end
    // hazard 3: taken jump/branch, flush IF/ID and ID/EX, fetch from the target next
    if (jb_flush) begin
        pc_sel      =   PC_JB_TARGET;
    end
    if (trap_enter) begin
        pc_sel      =   PC_MTVEC;
    end
    // prefetch: the next instruction returns into an empty ID (after D_stall is final)
    fetch_en    =   ~(D_valid & D_stall) & ~jb_flush & ~wfi_hold;
    
end
endmodule

`endif
