`ifndef __JB_UNIT_SV__
`define __JB_UNIT_SV__

`include "CPU_pkg.sv"

module JB_unit
    import  CPU_pkg::*;
(
    input   logic           E_is_branch,
    input   logic           E_is_jal,
    input   logic           E_is_jalr,
    input   logic   [2:0]   E_funct3,
    input   logic           E_is_mret,
    output  logic           E_jb_taken,

    input   logic   [31:0]  E_pc,
    input   logic   [31:0]  E_rs1_fwd,
    input   logic   [31:0]  E_rs2_fwd,
    input   logic   [31:0]  E_imm,
    input   logic   [31:0]  mepc_pc,
    output  logic   [31:0]  E_jb_link,
    output  logic   [31:0]  E_jb_target
);


//branch
always_comb begin
    if (E_is_branch) begin
        E_jb_target =   E_pc + E_imm;
        E_jb_link   =   32'b0;
        case (E_funct3)
            JB_BEQ:     E_jb_taken = (E_rs1_fwd == E_rs2_fwd)?                      1'b1: 1'b0;
            JB_BNE:     E_jb_taken = (E_rs1_fwd != E_rs2_fwd)?                      1'b1: 1'b0;
            JB_BLT:     E_jb_taken = ($signed(E_rs1_fwd) <  $signed(E_rs2_fwd))?     1'b1: 1'b0;
            JB_BGE:     E_jb_taken = ($signed(E_rs1_fwd) >= $signed(E_rs2_fwd))?    1'b1: 1'b0;
            JB_BLTU:    E_jb_taken = (E_rs1_fwd < E_rs2_fwd)?                       1'b1: 1'b0;
            JB_BGEU:    E_jb_taken = (E_rs1_fwd >= E_rs2_fwd)?                      1'b1: 1'b0;
            default:    E_jb_taken =                                                1'b0;
        endcase
    end
    else if (E_is_jal) begin
        E_jb_target =   E_pc + E_imm;
        E_jb_link   =   E_pc + 32'd4;
        E_jb_taken  =   1'b1;
    end
    else if (E_is_jalr) begin
        E_jb_target =   (E_rs1_fwd + E_imm) & ~32'd1; // imm unit: 2 bits, just like B-type
        E_jb_link   =   E_pc + 32'd4;
        E_jb_taken  =   1'b1;
    end
    else if (E_is_mret) begin
        E_jb_target = mepc_pc;
        E_jb_link   =   32'b0;
        E_jb_taken  = 1'b1;
    end
    else begin
        E_jb_target =   E_pc;
        E_jb_link   =   32'b0;
        E_jb_taken  =   1'b0;
    end
    
end



endmodule

`endif
