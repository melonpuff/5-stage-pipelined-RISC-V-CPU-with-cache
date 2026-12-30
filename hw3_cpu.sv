`ifndef __HW3_CPU_SV__
`define __HW3_CPU_SV__

`include "CPU_pkg.sv"
`include "adder.sv"
`include "ALU_int.sv"
`include "CSR.sv"
`include "CSR_unit.sv"
`include "Ctrl_decoder.sv"
`include "Ctrl_EX_MEM.sv"
`include "Ctrl_ID_EX.sv"
`include "Ctrl_IF_ID.sv"
`include "Ctrl_MEM_WB.sv"
`include "Decoder.sv"
`include "DM_ctrl.sv"
`include "Forward_unit.sv"
`include "FPU_adder.sv"
`include "FPU_comp.sv"
`include "Hazard_unit.sv"
`include "IM_ctrl.sv"
`include "IMM_extend.sv"
`include "JB_unit.sv"
`include "LD_filter.sv"
`include "mux2.sv"
`include "mux3.sv"
`include "Reg_EX_MEM.sv"
`include "Reg_ID_EX.sv"
`include "Reg_IF_ID.sv"
`include "Reg_MEM_WB.sv"
`include "Reg_pc.sv"
`include "Regfile.sv"
`include "Regfile_F.sv"
`include "ST_filter.sv"
`include "WB_ctrl.sv"
`include "WFI_ctrl.sv"
`include "FPU.sv"
`include "ALU.sv"

module hw3_cpu
    import  CPU_pkg::*;
(
    input   logic           clk, rst, external_irq,
    // Instr MEM
    input   logic           im_valid,
    input   logic   [31:0]  im_read_data,
    output  logic           im_req,
    output  logic   [31:0]  im_addr,
    // Data MEM
    input   logic           dm_valid,
    input   logic   [31:0]  dm_read_data,
    output  logic           dm_req,
    output  logic           dm_WEB,
    output  logic   [31:0]  dm_bit_en,
    output  logic   [31:0]  dm_addr,
    output  logic   [31:0]  dm_write_data,
    output  logic           wfi_sleep
);

// datapath wire
    // IF
    logic   [31:0]  F_pc_next;
    logic   [31:0]  F_pc;
    logic   [31:0]  F_pc_plus4;
    logic   [31:0]  mtvec_pc;           // from CSR: ISR entry
    logic   [31:0]  mepc_pc;            // from CSR: MRET target
    // ID
    logic   [31:0]  D_pc;
    logic   [31:0]  D_inst;
    logic   [4:0]   D_rs1_idx;
    logic   [4:0]   D_rs2_idx;
    logic   [31:0]  D_rs1_x;
    logic   [31:0]  D_rs2_x;
    logic   [31:0]  D_rs1_f;
    logic   [31:0]  D_rs2_f;
    logic   [31:0]  D_rs1_x_byp;
    logic   [31:0]  D_rs2_x_byp;
    logic   [31:0]  D_rs1_f_byp;
    logic   [31:0]  D_rs2_f_byp;
    logic   [31:0]  D_rs1_data;
    logic   [31:0]  D_rs2_data;
    logic   [31:0]  D_csr_data;         // CSR old value
    logic   [31:0]  D_imm;
    // EX
    logic   [31:0]  E_pc;
    logic   [31:0]  E_rs1_data;
    logic   [31:0]  E_rs2_data;
    logic   [31:0]  E_imm;
    logic   [31:0]  E_rs1_fwd;
    logic   [31:0]  E_rs2_fwd;
    logic   [31:0]  E_alu_a;
    logic   [31:0]  E_alu_b;
    logic   [31:0]  E_alu_out;
    logic   [31:0]  E_jb_link;
    logic   [31:0]  E_jb_target;
    logic   [31:0]  E_ex_result;
    logic   [31:0]  E_csr_data;         // CSR old value
    logic   [31:0]  E_csr_new_data;     // CSR new value (CSR_unit)
    // MEM
    logic   [31:0]  M_ex_result;
    logic   [31:0]  M_rs2_fwd;
    logic   [31:0]  M_ld_data;
    logic   [31:0]  M_csr_new_data;
    // WB
    logic   [31:0]  W_ex_result;
    logic   [31:0]  W_ld_data;
    logic   [31:0]  W_wb_data;
    logic   [31:0]  W_csr_new_data;

// controller wire
    // IF
    logic           pc_we;
    pc_sel_e        pc_sel;
    logic           fetch_en;
    logic           im_drop;
    logic           jb_flush;
    // ID
    logic           if_id_we;
    logic           D_valid;
    logic           D_stall;
    byp_sel_e       D_rs1_sel;
    byp_sel_e       D_rs2_sel;
    logic           D_rs1_is_fp;
    logic           D_rs2_is_fp;
    imm_type_e      D_imm_type;
    logic           D_is_csr;
    csr_inst_e      D_csr_inst;
    logic           D_csr_read;         // ID reads a CSR (Hazard_unit)
    logic           D_is_wfi;
    logic           D_is_mret;
    csr_index_e     D_csr_windex;       // writable CSR (Ctrl_decoder)
    logic   [5:0]   D_rd_tag;
    logic   [5:0]   D_rs1_tag;
    logic   [5:0]   D_rs2_tag;
    logic           D_reg_write;
    alu_op_e        D_alu_op;
    alu_a_sel_e     D_alu_a_sel;
    alu_b_sel_e     D_alu_b_sel;
    ex_sel_e        D_ex_sel;
    logic           D_is_branch;
    logic           D_is_jal;
    logic           D_is_jalr;
    logic   [2:0]   D_funct3;
    logic           D_mem_read;
    logic           D_mem_write;
    wb_sel_e        D_wb_sel;
    // EX
    logic           id_ex_we;
    logic           E_valid;
    logic   [5:0]   E_rd_tag;
    logic   [5:0]   E_rs1_tag;
    logic   [5:0]   E_rs2_tag;
    logic           E_reg_write;
    fwd_sel_e       E_rs1_sel;
    fwd_sel_e       E_rs2_sel;
    alu_a_sel_e     E_alu_a_sel;
    alu_b_sel_e     E_alu_b_sel;
    alu_op_e        E_alu_op;
    ex_sel_e        E_ex_sel;
    logic           E_is_branch;
    logic           E_is_jal;
    logic           E_is_jalr;
    logic   [2:0]   E_funct3;
    logic           E_jb_taken;
    logic           E_mem_read;
    logic           E_mem_write;
    wb_sel_e        E_wb_sel;
    csr_inst_e      E_csr_inst;         // from Ctrl_ID_EX
    csr_index_e     E_csr_windex;
    logic           E_is_wfi;
    logic           E_is_mret;          // to JB_unit: PC <- mepc
    // MEM
    logic           ex_mem_we;
    logic           M_valid;
    logic           M_stall;
    logic   [5:0]   M_rd_tag;
    logic           M_reg_write;
    logic   [2:0]   M_funct3;
    logic           M_mem_read;
    logic           M_mem_write;
    wb_sel_e        M_wb_sel;
    csr_index_e     M_csr_windex;
    logic           M_is_wfi;
    logic           M_is_mret;
    // WB
    logic           mem_wb_we;
    logic           W_valid;
    logic   [5:0]   W_rd_tag;
    logic           W_reg_write;
    wb_sel_e        W_wb_sel;
    logic   [4:0]   W_rd_idx;
    logic           W_rf_we_I;
    logic           W_rf_we_F;
    logic           W_instret_inc;
    // CSR / WFI
    logic           irq_pending;        // CSR -> WFI_ctrl
    logic           wfi_pc_we;          // WFI_ctrl -> CSR
    logic           trap_enter;         // WFI_ctrl -> CSR, Hazard_unit (PC <- mtvec)
    logic           wfi_hold;           // WFI_ctrl -> IM_ctrl, Hazard_unit
    logic           im_idle;            // IM_ctrl -> WFI_ctrl
    csr_index_e     W_csr_windex;       // from Ctrl_MEM_WB
    logic           W_is_wfi;
    logic           W_is_mret;
    logic           W_mret;             // WB_ctrl -> CSR: MIE <- MPIE (gated by W_valid)
    csr_index_e     W_csr_index;        // from WB_ctrl, CSR_NONE = no write

// ---------- datapath module ----------
// IF stage module
Reg_pc Reg_pc(
    .clk(clk),
    .rst(rst),
    .pc_we(pc_we),
    .F_pc_next(F_pc_next),
    .F_pc(F_pc)
);
mux3 pc_sel_mux(
    .in0_i(F_pc_plus4),
    .in1_i(E_jb_target),
    .in2_i(mtvec_pc),
    .sel(pc_sel),
    .out_o(F_pc_next)
);
adder pc_adder(
    .in0_i(F_pc),
    .in1_i(32'd4),
    .out_o(F_pc_plus4)
);

assign im_addr = F_pc;

// ID stage module
Reg_IF_ID Reg_IF_ID(
    .clk(clk),
    .rst(rst),
    .if_id_we(if_id_we),
    .F_pc(F_pc),
    .im_read_data(im_read_data),
    .D_pc(D_pc),
    .D_inst(D_inst)
);
Decoder Decoder(
    .D_inst(D_inst),
    .D_rs1_idx(D_rs1_idx),
    .D_rs2_idx(D_rs2_idx)
);
Regfile Regfile(
    .clk(clk),
    .rst(rst),
    .W_rd_idx(W_rd_idx),
    .W_rf_we_I(W_rf_we_I),
    .D_rs1_idx(D_rs1_idx),
    .D_rs2_idx(D_rs2_idx),
    .W_wb_data(W_wb_data),
    .D_rs1_x(D_rs1_x),
    .D_rs2_x(D_rs2_x)
);
Regfile_F Regfile_F(
    .clk(clk),
    .rst(rst),
    .W_rd_idx(W_rd_idx),
    .W_rf_we_F(W_rf_we_F),
    .D_rs1_idx(D_rs1_idx),
    .D_rs2_idx(D_rs2_idx),
    .W_wb_data(W_wb_data),
    .D_rs1_f(D_rs1_f),
    .D_rs2_f(D_rs2_f)
);
mux2 rs1_x_byp_mux (
    .in0_i(D_rs1_x),
    .in1_i(W_wb_data),
    .sel(D_rs1_sel),
    .out_o(D_rs1_x_byp)
);
mux2 rs2_x_byp_mux (
    .in0_i(D_rs2_x),
    .in1_i(W_wb_data),
    .sel(D_rs2_sel),
    .out_o(D_rs2_x_byp)
);
mux2 rs1_f_byp_mux (
    .in0_i(D_rs1_f),
    .in1_i(W_wb_data),
    .sel(D_rs1_sel),
    .out_o(D_rs1_f_byp)
);
mux2 rs2_f_byp_mux (
    .in0_i(D_rs2_f),
    .in1_i(W_wb_data),
    .sel(D_rs2_sel),
    .out_o(D_rs2_f_byp)
);
mux2 rs1_data_mux (
    .in0_i(D_rs1_x_byp),
    .in1_i(D_rs1_f_byp),
    .sel(D_rs1_is_fp),
    .out_o(D_rs1_data)
);
mux2 rs2_data_mux (
    .in0_i(D_rs2_x_byp),
    .in1_i(D_rs2_f_byp),
    .sel(D_rs2_is_fp),
    .out_o(D_rs2_data)
);
IMM_extend IMM_extend(
    .D_imm_type(D_imm_type),
    .D_inst(D_inst),
    .D_imm_ext(D_imm)
);
CSR CSR (
    .clk(clk),
    .rst(rst),
    .external_irq(external_irq),
    .D_inst(D_inst),
    .W_csr_new_data(W_csr_new_data),
    .D_csr_data(D_csr_data),
    .W_csr_windex(W_csr_index),     // from WB_ctrl (gated by W_valid)
    .E_pc(E_pc),
    .irq_pending(irq_pending),
    .mtvec_pc(mtvec_pc),
    .mepc_pc(mepc_pc),
    .W_instret_inc(W_instret_inc),  // from WB_ctrl
    .wfi_pc_we(wfi_pc_we),
    .trap_enter(trap_enter),
    .W_mret(W_mret)
);


// EX stage module
Reg_ID_EX Reg_ID_EX(
    .clk(clk),
    .rst(rst),
    .id_ex_we(id_ex_we),
    .D_pc(D_pc),
    .D_rs1_data(D_rs1_data),
    .D_rs2_data(D_rs2_data),
    .D_imm(D_imm),
    .D_csr_data(D_csr_data),
    .E_rs1_fwd(E_rs1_fwd),
    .E_rs2_fwd(E_rs2_fwd),
    .E_pc(E_pc),
    .E_rs1_data(E_rs1_data),
    .E_rs2_data(E_rs2_data),
    .E_imm(E_imm),
    .E_csr_data(E_csr_data)
);
mux3 rs1_fwd_mux (
    .in0_i(E_rs1_data),
    .in1_i(M_ex_result),
    .in2_i(W_wb_data),
    .sel(E_rs1_sel),
    .out_o(E_rs1_fwd)
);
mux3 rs2_fwd_mux (
    .in0_i(E_rs2_data),
    .in1_i(M_ex_result),
    .in2_i(W_wb_data),
    .sel(E_rs2_sel),
    .out_o(E_rs2_fwd)
);
mux3 alu_a_mux (
    .in0_i(E_pc),
    .in1_i(E_rs1_fwd),
    .in2_i(32'b0),
    .sel(E_alu_a_sel),
    .out_o(E_alu_a)
);
mux2 alu_b_mux (
    .in0_i(E_imm),
    .in1_i(E_rs2_fwd),
    .sel(E_alu_b_sel),
    .out_o(E_alu_b)
);
ALU ALU(
    .E_alu_op(E_alu_op),
    .E_alu_a(E_alu_a),
    .E_alu_b(E_alu_b),
    .E_alu_out(E_alu_out)
);
JB_unit JB_unit(
    .E_is_mret(E_is_mret),
    .mepc_pc(mepc_pc),
    .E_is_branch(E_is_branch),
    .E_is_jal(E_is_jal),
    .E_is_jalr(E_is_jalr),
    .E_funct3(E_funct3),
    .E_jb_taken(E_jb_taken),
    .E_pc(E_pc),
    .E_rs1_fwd(E_rs1_fwd),
    .E_rs2_fwd(E_rs2_fwd),
    .E_imm(E_imm),
    .E_jb_link(E_jb_link),
    .E_jb_target(E_jb_target)
);
mux3 ex_result_mux (
    .in0_i(E_alu_out),
    .in1_i(E_jb_link),
    .in2_i(E_csr_data),
    .sel(E_ex_sel),
    .out_o(E_ex_result)
);
CSR_unit CSR_unit(
    .E_csr_inst(E_csr_inst),
    .E_csr_data(E_csr_data),
    .E_rs1_fwd(E_rs1_fwd),
    .E_imm(E_imm),
    .E_csr_new_data(E_csr_new_data)
);

// MEM stage module
Reg_EX_MEM Reg_EX_MEM(
    .clk(clk),
    .rst(rst),
    .ex_mem_we(ex_mem_we),
    .E_csr_new_data(E_csr_new_data),
    .E_ex_result(E_ex_result),
    .E_rs2_fwd(E_rs2_fwd),
    .M_ex_result(M_ex_result),
    .M_rs2_fwd(M_rs2_fwd),
    .M_csr_new_data(M_csr_new_data)
);
ST_filter ST_filter(
    .M_funct3(M_funct3),
    .M_ex_result_2b(M_ex_result[1:0]),
    .M_rs2_fwd(M_rs2_fwd),
    .dm_write_data(dm_write_data),
    .dm_bit_en(dm_bit_en)
);
LD_filter LD_filter(
    .M_funct3(M_funct3),
    .M_ex_result_2b(M_ex_result[1:0]),
    .dm_read_data(dm_read_data),
    .M_ld_data(M_ld_data)
);

assign dm_addr = M_ex_result;

// WB stage module
Reg_MEM_WB Reg_MEM_WB(
    .clk(clk),
    .rst(rst),
    .mem_wb_we(mem_wb_we),
    .M_ex_result(M_ex_result),
    .M_ld_data(M_ld_data),
    .M_csr_new_data(M_csr_new_data),
    .W_ex_result(W_ex_result),
    .W_ld_data(W_ld_data),
    .W_csr_new_data(W_csr_new_data)
);
mux2 wb_data_mux (
    .in0_i(W_ex_result),
    .in1_i(W_ld_data),
    .sel(W_wb_sel),
    .out_o(W_wb_data)
);

// ---------- controller module ----------
// ID stage module
Ctrl_decoder Ctrl_decoder(
    .D_inst(D_inst),
    .D_rd_tag(D_rd_tag),
    .D_rs1_tag(D_rs1_tag),
    .D_rs2_tag(D_rs2_tag),
    .D_reg_write(D_reg_write),
    .D_alu_op(D_alu_op),
    .D_alu_a_sel(D_alu_a_sel),
    .D_alu_b_sel(D_alu_b_sel),
    .D_ex_sel(D_ex_sel),
    .D_is_branch(D_is_branch),
    .D_is_jal(D_is_jal),
    .D_is_jalr(D_is_jalr),
    .D_funct3(D_funct3),
    .D_mem_read(D_mem_read),
    .D_mem_write(D_mem_write),
    .D_wb_sel(D_wb_sel),
    .D_rs1_is_fp(D_rs1_is_fp),
    .D_rs2_is_fp(D_rs2_is_fp),
    .D_imm_type(D_imm_type),
    .D_is_csr(D_is_csr),
    .D_csr_inst(D_csr_inst),
    .D_csr_read(D_csr_read),
    .D_csr_windex(D_csr_windex),
    .D_is_wfi(D_is_wfi),
    .D_is_mret(D_is_mret)
);
Ctrl_IF_ID Ctrl_IF_ID(
    .clk(clk),
    .rst(rst),
    .D_stall(D_stall),
    .if_id_we(if_id_we),
    .jb_flush(jb_flush),
    .D_valid(D_valid)
);

// EX stage module
Ctrl_ID_EX Ctrl_ID_EX(
    .clk(clk),
    .rst(rst),
    .id_ex_we(id_ex_we),
    .D_valid(D_valid),
    .D_stall(D_stall),
    .jb_flush(jb_flush),
    .D_rd_tag(D_rd_tag),
    .D_rs1_tag(D_rs1_tag),
    .D_rs2_tag(D_rs2_tag),
    .D_reg_write(D_reg_write),
    .D_alu_op(D_alu_op),
    .D_alu_a_sel(D_alu_a_sel),
    .D_alu_b_sel(D_alu_b_sel),
    .D_ex_sel(D_ex_sel),
    .D_is_branch(D_is_branch),
    .D_is_jal(D_is_jal),
    .D_is_jalr(D_is_jalr),
    .D_funct3(D_funct3),
    .D_mem_read(D_mem_read),
    .D_mem_write(D_mem_write),
    .D_wb_sel(D_wb_sel),
    .D_csr_inst(D_csr_inst),
    .D_csr_windex(D_csr_windex),
    .D_is_wfi(D_is_wfi),
    .D_is_mret(D_is_mret),
    .E_valid(E_valid),
    .E_rd_tag(E_rd_tag),
    .E_rs1_tag(E_rs1_tag),
    .E_rs2_tag(E_rs2_tag),
    .E_reg_write(E_reg_write),
    .E_alu_op(E_alu_op),
    .E_alu_a_sel(E_alu_a_sel),
    .E_alu_b_sel(E_alu_b_sel),
    .E_ex_sel(E_ex_sel),
    .E_is_branch(E_is_branch),
    .E_is_jal(E_is_jal),
    .E_is_jalr(E_is_jalr),
    .E_funct3(E_funct3),
    .E_mem_read(E_mem_read),
    .E_mem_write(E_mem_write),
    .E_wb_sel(E_wb_sel),
    .E_csr_inst(E_csr_inst),
    .E_csr_windex(E_csr_windex),
    .E_is_wfi(E_is_wfi),
    .E_is_mret(E_is_mret)
);
Forward_unit Forward_unit(
    .D_rs1_tag(D_rs1_tag),
    .D_rs2_tag(D_rs2_tag),
    .E_rs1_tag(E_rs1_tag),
    .E_rs2_tag(E_rs2_tag),
    .M_valid(M_valid),
    .M_reg_write(M_reg_write),
    .M_mem_read(M_mem_read),
    .M_rd_tag(M_rd_tag),
    .W_valid(W_valid),
    .W_reg_write(W_reg_write),
    .W_rd_tag(W_rd_tag),
    .E_rs1_sel(E_rs1_sel),
    .E_rs2_sel(E_rs2_sel),
    .D_rs1_sel(D_rs1_sel),
    .D_rs2_sel(D_rs2_sel)
);
Hazard_unit Hazard_unit(
    .D_valid(D_valid),
    .E_valid(E_valid),
    .M_valid(M_valid),
    .W_valid(W_valid),
    .D_csr_read(D_csr_read),
    .E_csr_windex(E_csr_windex),
    .M_csr_windex(M_csr_windex),
    .W_csr_windex(W_csr_windex),
    .E_rd_tag(E_rd_tag),
    .D_rs1_tag(D_rs1_tag),
    .D_rs2_tag(D_rs2_tag),
    .E_mem_read(E_mem_read),
    .M_stall(M_stall),
    .im_valid(im_valid),
    .E_jb_taken(E_jb_taken),
    .im_drop(im_drop),
    .mem_wb_we(mem_wb_we),
    .ex_mem_we(ex_mem_we),
    .id_ex_we(id_ex_we),
    .D_stall(D_stall),
    .if_id_we(if_id_we),
    .pc_we(pc_we),
    .pc_sel(pc_sel),
    .fetch_en(fetch_en),
    .jb_flush(jb_flush),
    .wfi_hold(wfi_hold),
    .trap_enter(trap_enter)
);

// MEM stage module
Ctrl_EX_MEM Ctrl_EX_MEM(
    .clk(clk),
    .rst(rst),
    .ex_mem_we(ex_mem_we),
    .E_valid(E_valid),
    .E_rd_tag(E_rd_tag),
    .E_reg_write(E_reg_write),
    .E_funct3(E_funct3),
    .E_mem_read(E_mem_read),
    .E_mem_write(E_mem_write),
    .E_wb_sel(E_wb_sel),
    .E_csr_windex(E_csr_windex),
    .E_is_wfi(E_is_wfi),
    .E_is_mret(E_is_mret),
    .M_valid(M_valid),
    .M_rd_tag(M_rd_tag),
    .M_reg_write(M_reg_write),
    .M_funct3(M_funct3),
    .M_mem_read(M_mem_read),
    .M_mem_write(M_mem_write),
    .M_wb_sel(M_wb_sel),
    .M_csr_windex(M_csr_windex),
    .M_is_wfi(M_is_wfi),
    .M_is_mret(M_is_mret)
);

// WB stage module
Ctrl_MEM_WB Ctrl_MEM_WB(
    .clk(clk),
    .rst(rst),
    .mem_wb_we(mem_wb_we),
    .M_valid(M_valid),
    .M_rd_tag(M_rd_tag),
    .M_reg_write(M_reg_write),
    .M_wb_sel(M_wb_sel),
    .M_csr_windex(M_csr_windex),
    .M_is_wfi(M_is_wfi),
    .M_is_mret(M_is_mret),
    .W_valid(W_valid),
    .W_rd_tag(W_rd_tag),
    .W_reg_write(W_reg_write),
    .W_wb_sel(W_wb_sel),
    .W_csr_windex(W_csr_windex),
    .W_is_wfi(W_is_wfi),
    .W_is_mret(W_is_mret)
);
WB_ctrl WB_ctrl(
    .W_valid(W_valid),
    .W_rd_tag(W_rd_tag),
    .W_reg_write(W_reg_write),
    .W_csr_windex(W_csr_windex),
    .W_is_mret(W_is_mret),
    .W_csr_index(W_csr_index),
    .W_mret(W_mret),
    .W_instret_inc(W_instret_inc),
    .W_rf_we_F(W_rf_we_F),
    .W_rd_idx(W_rd_idx),
    .W_rf_we_I(W_rf_we_I)
);

// memory handshake
IM_ctrl IM_ctrl(
    .clk(clk),
    .rst(rst),
    .wfi_hold(wfi_hold),
    .fetch_en(fetch_en),
    .im_valid(im_valid),
    .jb_flush(jb_flush),
    .im_req(im_req),
    .im_drop(im_drop),
    .im_idle(im_idle)
);
DM_ctrl DM_ctrl(
    .clk(clk),
    .rst(rst),
    .dm_valid(dm_valid),
    .M_valid(M_valid),
    .M_mem_read(M_mem_read),
    .M_mem_write(M_mem_write),
    .dm_req(dm_req),
    .dm_WEB(dm_WEB),
    .M_stall(M_stall)
);

// WFI / interrupt entry
WFI_ctrl WFI_ctrl(
    .clk(clk),
    .rst(rst),
    .D_valid(D_valid),
    .D_is_wfi(D_is_wfi),
    .E_valid(E_valid),
    .E_is_wfi(E_is_wfi),
    .W_valid(W_valid),
    .W_is_wfi(W_is_wfi),
    .im_idle(im_idle),
    .irq_pending(irq_pending),
    .wfi_hold(wfi_hold),
    .wfi_pc_we(wfi_pc_we),
    .wfi_sleep(wfi_sleep),
    .trap_enter(trap_enter)
);

endmodule

`endif
