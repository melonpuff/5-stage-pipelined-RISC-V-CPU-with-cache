`ifndef __CTRL_DECODER_SV__
`define __CTRL_DECODER_SV__

`include "CPU_pkg.sv"

module Ctrl_decoder
    import CPU_pkg::*;
(
    input   logic   [31:0]  D_inst,
    output  logic   [5:0]   D_rd_tag,
    output  logic   [5:0]   D_rs1_tag,
    output  logic   [5:0]   D_rs2_tag,
    output  logic           D_reg_write,
    output  alu_op_e        D_alu_op,
    output  alu_a_sel_e     D_alu_a_sel,
    output  alu_b_sel_e     D_alu_b_sel,
    output  ex_sel_e        D_ex_sel,
    output  logic           D_is_branch,
    output  logic           D_is_jal,
    output  logic           D_is_jalr,
    output  logic   [2:0]   D_funct3,
    output  logic           D_mem_read,
    output  logic           D_mem_write,
    output  wb_sel_e        D_wb_sel,
    output  csr_inst_e      D_csr_inst,
    output  csr_index_e     D_csr_windex,
    output  logic           D_csr_read, // to hazzard unit
    // Control signal to ID stage
    output  logic           D_rs1_is_fp,
    output  logic           D_rs2_is_fp,
    output  imm_type_e      D_imm_type,
    output  logic           D_is_csr,
    output  logic           D_is_wfi,
    output  logic           D_is_mret
);

logic   [6:0]   opcode;
logic   [2:0]   funct3;
logic   [6:0]   funct7;
logic   [4:0]   rs2;
logic   [1:0]   csr_imm;
logic           rd_is_fp;       // rd is an f register (FP ops, FLW)

assign  opcode   =  D_inst[6:0];
assign  funct3   =  D_inst[14:12];
assign  funct7   =  D_inst[31:25];
assign  rs2      =  D_inst[24:20];


assign  D_funct3    =   funct3;
assign  csr_imm     =   {D_inst[21], D_inst[27]};   // {imm[1], imm[7]} = {is_instret, is_high}



// instruction class: only used inside Ctrl_decoder
typedef enum logic [3:0] {
    INST_R,         // R-type: RV32I, M, B register forms
    INST_I,         // I-type ALU: ADDI ... SRAI, CLZ / CTZ / CPOP
    INST_DSP,       // DOTP4, SADD8, SSUB8, ABS, CLIP8
    INST_FP,        // FADD, FSUB, FMIN, FMAX
    INST_LOAD,      // LB, LH, LW, LBU, LHU
    INST_FLW,
    INST_STORE,     // SB, SH, SW
    INST_FSW,
    INST_BRANCH,    // BEQ, BNE, BLT, BGE, BLTU, BGEU
    INST_JAL,
    INST_JALR,
    INST_LUI,
    INST_AUIPC,
    INST_CSR,       // RDCYCLE[H], RDINSTRET[H]
    INST_ILLEGAL
} inst_type_e;

inst_type_e     inst_type;

// instruction class from the opcode
always_comb begin
    case(opcode)
        7'b011_0011:    inst_type = INST_R;
        7'b001_0011:    inst_type = INST_I;
        7'b000_1011:    inst_type = INST_DSP;
        7'b101_0011:    inst_type = INST_FP;
        7'b000_0011:    inst_type = INST_LOAD;
        7'b000_0111:    inst_type = INST_FLW;
        7'b010_0011:    inst_type = INST_STORE;
        7'b010_0111:    inst_type = INST_FSW;
        7'b110_0011:    inst_type = INST_BRANCH;
        7'b110_1111:    inst_type = INST_JAL;
        7'b110_0111:    inst_type = INST_JALR;
        7'b011_0111:    inst_type = INST_LUI;
        7'b001_0111:    inst_type = INST_AUIPC;
        7'b111_0011:    inst_type = INST_CSR;
        default:        inst_type = INST_ILLEGAL;
    endcase
end

// ALU operation
always_comb begin
    // loads / stores (rs1 + imm), LUI (0 + imm), AUIPC (pc + imm) and CSR (0 + csr)
    // all use ADD; for branches and jumps the ALU result is unused
    D_alu_op = ALU_ADD;

    case(inst_type)
        INST_R: begin                   
            case({funct7, funct3})
                // R-type
                {7'b000_0000, 3'b000}: D_alu_op = ALU_ADD;
                {7'b010_0000, 3'b000}: D_alu_op = ALU_SUB;
                {7'b000_0000, 3'b001}: D_alu_op = ALU_SLL;
                {7'b000_0000, 3'b010}: D_alu_op = ALU_SLT;
                {7'b000_0000, 3'b011}: D_alu_op = ALU_SLTU;
                {7'b000_0000, 3'b100}: D_alu_op = ALU_XOR;
                {7'b000_0000, 3'b101}: D_alu_op = ALU_SRL;
                {7'b010_0000, 3'b101}: D_alu_op = ALU_SRA;
                {7'b000_0000, 3'b110}: D_alu_op = ALU_OR;
                {7'b000_0000, 3'b111}: D_alu_op = ALU_AND;
                // M-type
                {7'b000_0001, 3'b000}: D_alu_op = ALU_MUL;
                {7'b000_0001, 3'b001}: D_alu_op = ALU_MULH;
                {7'b000_0001, 3'b010}: D_alu_op = ALU_MULHSU;
                {7'b000_0001, 3'b011}: D_alu_op = ALU_MULHU;
                // B-extension
                {7'b000_0101, 3'b100}: D_alu_op = ALU_MIN;
                {7'b000_0101, 3'b101}: D_alu_op = ALU_MINU;
                {7'b000_0101, 3'b110}: D_alu_op = ALU_MAX;
                {7'b000_0101, 3'b111}: D_alu_op = ALU_MAXU;
                {7'b011_0000, 3'b001}: D_alu_op = ALU_ROL;
                {7'b011_0000, 3'b101}: D_alu_op = ALU_ROR;
                {7'b001_0100, 3'b001}: D_alu_op = ALU_BSET;
                {7'b010_0100, 3'b001}: D_alu_op = ALU_BCLR;
                {7'b010_0100, 3'b101}: D_alu_op = ALU_BEXT;
                default:               D_alu_op = ALU_ADD;
            endcase
        end
        INST_I: begin                   
            case(funct3)
                // I-type
                3'b000: D_alu_op = ALU_ADD;     // ADDI
                3'b010: D_alu_op = ALU_SLT;     // SLTI
                3'b011: D_alu_op = ALU_SLTU;    // SLTIU
                3'b100: D_alu_op = ALU_XOR;     // XORI
                3'b110: D_alu_op = ALU_OR;      // ORI
                3'b111: D_alu_op = ALU_AND;     // ANDI
                3'b001: begin
                    if (funct7 == 7'b011_0000) begin
                        // B-extension B unary ops: rs2 select
                        case(rs2)
                            5'b0_0000:  D_alu_op = ALU_CLZ;
                            5'b0_0001:  D_alu_op = ALU_CTZ;
                            5'b0_0010:  D_alu_op = ALU_CPOP;
                            default:    D_alu_op = ALU_ADD;
                        endcase
                    end
                    else D_alu_op = ALU_SLL;    // SLLI
                end
                3'b101: begin
                    if (funct7 == 7'b010_0000) D_alu_op = ALU_SRA;   // SRAI
                    else                       D_alu_op = ALU_SRL;   // SRLI
                end
                default: D_alu_op = ALU_ADD;
            endcase
        end
        INST_DSP: begin                 // DSP
            case(funct3)
                3'b000:     D_alu_op = ALU_DOTP4;
                3'b001:     D_alu_op = ALU_SADD8;
                3'b010:     D_alu_op = ALU_SSUB8;
                3'b011:     D_alu_op = ALU_ABS;
                3'b100:     D_alu_op = ALU_CLIP8;
                default:    D_alu_op = ALU_ADD;
            endcase
        end
        INST_FP: begin                  // F (OP-FP)
            case(funct7)
                7'b000_0000: D_alu_op = ALU_FADD;
                7'b000_0100: D_alu_op = ALU_FSUB;
                7'b001_0100: begin
                    if (funct3 == 3'b000) D_alu_op = ALU_FMIN;
                    else                  D_alu_op = ALU_FMAX;
                end
                default:     D_alu_op = ALU_ADD;
            endcase
        end
        INST_LOAD, INST_FLW, INST_STORE, INST_FSW,     // rs1 + imm
        INST_LUI, INST_AUIPC, INST_CSR:                 // 0 + imm, pc + imm, 0 + csr
                     D_alu_op = ALU_ADD;
        INST_BRANCH, INST_JAL, INST_JALR:               // handled by JB_unit
                     D_alu_op = ALU_ADD;                // ALU result unused
        default:     D_alu_op = ALU_ADD;
    endcase
end


always_comb begin
    D_reg_write =   1'b0;
    D_alu_a_sel =   ALU_A_ZERO;
    D_alu_b_sel =   ALU_B_RS2_FWD;
    D_ex_sel    =   EX_ALU_OUT;
    D_is_branch =   1'b0;
    D_is_jal    =   1'b0;
    D_is_jalr   =   1'b0;
    D_mem_read  =   1'b0;
    D_mem_write =   1'b0;
    D_wb_sel    =   WB_EX_RESULT;
    D_rs1_is_fp =   1'b0;
    D_rs2_is_fp =   1'b0;
    rd_is_fp    =   1'b0;
    D_imm_type  =   IMM_I_TYPE;
    D_is_csr    =   1'b0;
    D_rs1_tag   =   6'b0;
    D_rs2_tag   =   6'b0;
    D_rd_tag    =   6'b0;
    case(inst_type)
        INST_R: begin
            D_reg_write =   1'b1;
            D_alu_a_sel =   ALU_A_RS1_FWD;
            D_alu_b_sel =   ALU_B_RS2_FWD;
            D_ex_sel    =   EX_ALU_OUT;
            D_is_branch =   1'b0;
            D_is_jal    =   1'b0;
            D_is_jalr   =   1'b0;
            D_mem_read  =   1'b0;
            D_mem_write =   1'b0;
            D_wb_sel    =   WB_EX_RESULT;
            D_rs1_is_fp =   1'b0;
            D_rs2_is_fp =   1'b0;
            rd_is_fp    =   1'b0;
            // D_imm_type X
            D_is_csr    =   1'b0;
            D_rs1_tag   =   {D_rs1_is_fp, D_inst[19:15]};
            D_rs2_tag   =   {D_rs2_is_fp, D_inst[24:20]};
            D_rd_tag    =   {rd_is_fp,    D_inst[11:7]};
        end
        INST_I: begin
            D_reg_write =   1'b1;
            D_alu_a_sel =   ALU_A_RS1_FWD;
            D_alu_b_sel =   ALU_B_IMM;
            D_ex_sel    =   EX_ALU_OUT;
            D_is_branch =   1'b0;
            D_is_jal    =   1'b0;
            D_is_jalr   =   1'b0;
            D_mem_read  =   1'b0;
            D_mem_write =   1'b0;
            D_wb_sel    =   WB_EX_RESULT;
            D_rs1_is_fp =   1'b0;
            D_rs2_is_fp =   1'b0;
            rd_is_fp    =   1'b0;
            D_imm_type  =   IMM_I_TYPE;
            D_is_csr    =   1'b0;
            D_rs1_tag   =   {D_rs1_is_fp, D_inst[19:15]};
            // D_rs2_tag X
            D_rd_tag    =   {rd_is_fp,    D_inst[11:7]};
        end
        INST_DSP: begin
            D_reg_write =   1'b1;
            D_alu_a_sel =   ALU_A_RS1_FWD;
            D_alu_b_sel =   ALU_B_RS2_FWD;
            D_ex_sel    =   EX_ALU_OUT;
            D_is_branch =   1'b0;
            D_is_jal    =   1'b0;
            D_is_jalr   =   1'b0;
            D_mem_read  =   1'b0;
            D_mem_write =   1'b0;
            D_wb_sel    =   WB_EX_RESULT;
            D_rs1_is_fp =   1'b0;
            D_rs2_is_fp =   1'b0;
            rd_is_fp    =   1'b0;
            // D_imm_type X
            D_is_csr    =   1'b0;
            D_rs1_tag   =   {D_rs1_is_fp, D_inst[19:15]};
            D_rs2_tag   =   {D_rs2_is_fp, D_inst[24:20]};
            D_rd_tag    =   {rd_is_fp,    D_inst[11:7]};
        end
        INST_FP: begin
            D_reg_write =   1'b1;
            D_alu_a_sel =   ALU_A_RS1_FWD;
            D_alu_b_sel =   ALU_B_RS2_FWD;
            D_ex_sel    =   EX_ALU_OUT;
            D_is_branch =   1'b0;
            D_is_jal    =   1'b0;
            D_is_jalr   =   1'b0;
            D_mem_read  =   1'b0;
            D_mem_write =   1'b0;
            D_wb_sel    =   WB_EX_RESULT;
            D_rs1_is_fp =   1'b1;
            D_rs2_is_fp =   1'b1;
            rd_is_fp    =   1'b1;
            // D_imm_type X
            D_is_csr    =   1'b0;
            D_rs1_tag   =   {D_rs1_is_fp, D_inst[19:15]};
            D_rs2_tag   =   {D_rs2_is_fp, D_inst[24:20]};
            D_rd_tag    =   {rd_is_fp,    D_inst[11:7]};
        end
        INST_LOAD: begin
            D_reg_write =   1'b1;
            D_alu_a_sel =   ALU_A_RS1_FWD;
            D_alu_b_sel =   ALU_B_IMM;
            D_ex_sel    =  EX_ALU_OUT;
            D_is_branch =   1'b0;
            D_is_jal    =   1'b0;
            D_is_jalr   =   1'b0;
            D_mem_read  =   1'b1;
            D_mem_write =   1'b0;
            D_wb_sel    =   WB_LD_DATA;
            D_rs1_is_fp =   1'b0;
            D_rs2_is_fp =   1'b0;
            rd_is_fp    =   1'b0;
            D_imm_type  =   IMM_I_TYPE;
            D_is_csr    =   1'b0;
            D_rs1_tag   =   {D_rs1_is_fp, D_inst[19:15]};
            // D_rs2_tag X
            D_rd_tag    =   {rd_is_fp,    D_inst[11:7]};
        end
        INST_FLW: begin
            D_reg_write =   1'b1;
            D_alu_a_sel =   ALU_A_RS1_FWD;
            D_alu_b_sel =   ALU_B_IMM;
            D_ex_sel    =  EX_ALU_OUT;
            D_is_branch =   1'b0;
            D_is_jal    =   1'b0;
            D_is_jalr   =   1'b0;
            D_mem_read  =   1'b1;
            D_mem_write =   1'b0;
            D_wb_sel    =   WB_LD_DATA;
            D_rs1_is_fp =   1'b0;
            D_rs2_is_fp =   1'b0;
            rd_is_fp    =   1'b1;
            D_imm_type  =   IMM_I_TYPE;
            D_is_csr    =   1'b0;
            D_rs1_tag   =   {D_rs1_is_fp, D_inst[19:15]};
            // D_rs2_tag X
            D_rd_tag    =   {rd_is_fp,    D_inst[11:7]};
        end
        INST_STORE: begin
            D_reg_write =   1'b0;
            D_alu_a_sel =   ALU_A_RS1_FWD;
            D_alu_b_sel =   ALU_B_IMM;
            D_ex_sel    =  EX_ALU_OUT;
            D_is_branch =   1'b0;
            D_is_jal    =   1'b0;
            D_is_jalr   =   1'b0;
            D_mem_read  =   1'b0;
            D_mem_write =   1'b1;
            // D_wb_sel X
            D_rs1_is_fp =   1'b0;
            D_rs2_is_fp =   1'b0;
            rd_is_fp    =   1'b0;
            D_imm_type  =   IMM_S_TYPE;
            D_is_csr    =   1'b0;
            D_rs1_tag   =   {D_rs1_is_fp, D_inst[19:15]};
            D_rs2_tag   =   {D_rs2_is_fp, D_inst[24:20]};
            // D_rd_tag X
        end
        INST_FSW: begin
            D_reg_write =   1'b0;
            D_alu_a_sel =   ALU_A_RS1_FWD;
            D_alu_b_sel =   ALU_B_IMM;
            D_ex_sel    =  EX_ALU_OUT;
            D_is_branch =   1'b0;
            D_is_jal    =   1'b0;
            D_is_jalr   =   1'b0;
            D_mem_read  =   1'b0;
            D_mem_write =   1'b1;
            // D_wb_sel X
            D_rs1_is_fp =   1'b0;
            D_rs2_is_fp =   1'b1;
            rd_is_fp    =   1'b0;
            D_imm_type  =   IMM_S_TYPE;
            D_is_csr    =   1'b0;
            D_rs1_tag   =   {D_rs1_is_fp, D_inst[19:15]};
            D_rs2_tag   =   {D_rs2_is_fp, D_inst[24:20]};
            // D_rd_tag X
        end
        INST_BRANCH: begin
            D_reg_write =   1'b0;
            // D_alu_a_sel X
            // D_alu_b_sel X
            // EX_JB_LINK X
            D_is_branch =   1'b1;
            D_is_jal    =   1'b0;
            D_is_jalr   =   1'b0;
            D_mem_read  =   1'b0;
            D_mem_write =   1'b0;
            // D_wb_sel X
            D_rs1_is_fp =   1'b0;
            D_rs2_is_fp =   1'b0;
            rd_is_fp    =   1'b0;
            D_imm_type  =   IMM_B_TYPE;
            D_is_csr    =   1'b0;
            D_rs1_tag   =   {D_rs1_is_fp, D_inst[19:15]};
            D_rs2_tag   =   {D_rs2_is_fp, D_inst[24:20]};
            // D_rd_tag X
        end
        INST_JAL: begin
            D_reg_write =   1'b1;
            // D_alu_a_sel X
            // D_alu_b_sel X
            D_ex_sel    =  EX_JB_LINK;
            D_is_branch =   1'b0;
            D_is_jal    =   1'b1;
            D_is_jalr   =   1'b0;
            D_mem_read  =   1'b0;
            D_mem_write =   1'b0;
            D_wb_sel    =   WB_EX_RESULT;
            D_rs1_is_fp =   1'b0;
            D_rs2_is_fp =   1'b0;
            rd_is_fp    =   1'b0;
            D_imm_type  =   IMM_J_TYPE;
            D_is_csr    =   1'b0;
            // D_rs1_tag X
            // D_rs2_tag X
            D_rd_tag    =   {rd_is_fp,    D_inst[11:7]};
        end
        INST_JALR: begin
            D_reg_write =   1'b1;
            // D_alu_a_sel X
            // D_alu_b_sel X
            D_ex_sel    =  EX_JB_LINK;
            D_is_branch =   1'b0;
            D_is_jal    =   1'b0;
            D_is_jalr   =   1'b1;
            D_mem_read  =   1'b0;
            D_mem_write =   1'b0;
            D_wb_sel    =   WB_EX_RESULT;
            D_rs1_is_fp =   1'b0;
            D_rs2_is_fp =   1'b0;
            rd_is_fp    =   1'b0;
            D_imm_type  =   IMM_I_TYPE;
            D_is_csr    =   1'b0;
            D_rs1_tag   =   {D_rs1_is_fp, D_inst[19:15]};
            // D_rs2_tag X
            D_rd_tag    =   {rd_is_fp,    D_inst[11:7]};
        end
        INST_LUI: begin
            D_reg_write =   1'b1;
            D_alu_a_sel =   ALU_A_ZERO;
            D_alu_b_sel =   ALU_B_IMM;
            D_ex_sel    =  EX_ALU_OUT;
            D_is_branch =   1'b0;
            D_is_jal    =   1'b0;
            D_is_jalr   =   1'b0;
            D_mem_read  =   1'b0;
            D_mem_write =   1'b0;
            D_wb_sel    =   WB_EX_RESULT;
            D_rs1_is_fp =   1'b0;
            D_rs2_is_fp =   1'b0;
            rd_is_fp    =   1'b0;
            D_imm_type  =   IMM_U_TYPE;
            D_is_csr    =   1'b0;
            // D_rs1_tag X
            // D_rs2_tag X
            D_rd_tag    =   {rd_is_fp,    D_inst[11:7]};
        end
        INST_AUIPC: begin
            D_reg_write =   1'b1;
            D_alu_a_sel =   ALU_A_PC;
            D_alu_b_sel =   ALU_B_IMM;
            D_ex_sel    =  EX_ALU_OUT;
            D_is_branch =   1'b0;
            D_is_jal    =   1'b0;
            D_is_jalr   =   1'b0;
            D_mem_read  =   1'b0;
            D_mem_write =   1'b0;
            D_wb_sel    =   WB_EX_RESULT;
            D_rs1_is_fp =   1'b0;
            D_rs2_is_fp =   1'b0;
            rd_is_fp    =   1'b0;
            D_imm_type  =   IMM_U_TYPE;
            D_is_csr    =   1'b0;
            // D_rs1_tag X
            // D_rs2_tag X
            D_rd_tag    =   {rd_is_fp,    D_inst[11:7]};
        end
        INST_CSR: begin
            D_reg_write =   (D_csr_inst != CSR_INST_NONE);   // exclude WFI, MRET
            // D_alu_a_sel X
            // D_alu_b_sel x
            D_ex_sel    =   EX_CSR_DATA;
            D_is_branch =   1'b0;
            D_is_jal    =   1'b0;
            D_is_jalr   =   1'b0;
            D_mem_read  =   1'b0;
            D_mem_write =   1'b0;
            D_wb_sel    =   WB_EX_RESULT;
            D_rs1_is_fp = 1'b0;
            // D_rs2_is_fp X
            rd_is_fp    =   1'b0; // actually dont care
            D_imm_type  = IMM_Z_TYPE;
            D_is_csr    =   1'b1;
            D_rs1_tag   =   {D_rs1_is_fp, D_inst[19:15]};
            // D_rs2_tag X
            D_rd_tag    =   {rd_is_fp,    D_inst[11:7]};
        end
        default:;      
    endcase
end


assign D_csr_read = D_is_mret                                         // MRET reads mepc
                  || ((D_csr_inst != CSR_INST_NONE)
                      && !(((D_csr_inst == CSRRW) || (D_csr_inst == CSRRWI))
                           && (D_inst[11:7] == 5'd0)));

assign D_is_wfi  = (D_inst == 32'h1050_0073);
assign D_is_mret = (D_inst == 32'h3020_0073);


// D_csr_inst
always_comb begin
    if (inst_type == INST_CSR) begin
        case(funct3)
            3'b001: D_csr_inst = CSRRW;
            3'b010: begin
                case (D_inst[31:20])
                    12'hC00: D_csr_inst = RDCYCLE;
                    12'hC80: D_csr_inst = RDCYCLEH;
                    12'hC02: D_csr_inst = RDINSTRET;
                    12'hC82: D_csr_inst = RDINSTRETH;
                    default: D_csr_inst = CSRRS;     
                endcase
            end
            3'b011: D_csr_inst = CSRRC;
            3'b101: D_csr_inst = CSRRWI;
            3'b110: D_csr_inst = CSRRSI;
            3'b111: D_csr_inst = CSRRCI;
            default: D_csr_inst = CSR_INST_NONE; 
        endcase
    end
    else begin
        D_csr_inst = CSR_INST_NONE;
    end 
end

always_comb begin
    D_csr_windex = CSR_NONE;
    if (inst_type == INST_CSR) begin
        case (D_inst[31:20])
            12'h300: D_csr_windex = CSR_MSTATUS;
            12'h304: D_csr_windex = CSR_MIE;
            12'h305: D_csr_windex = CSR_MTVEC;
            12'h341: D_csr_windex = CSR_MEPC;
            default: D_csr_windex = CSR_NONE;
        endcase
    end
end

endmodule

`endif
