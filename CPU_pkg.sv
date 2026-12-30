`ifndef __CPU_PKG_SV__
`define __CPU_PKG_SV__

package CPU_pkg;

    // constants
    localparam logic [31:0] RESET_PC = 32'h0001_0000;   
    
    // ALU operation: Ctrl_decoder -> Ctrl_ID_EX -> ALU
    typedef enum logic [5:0] {
        // RV32I
        ALU_ADD,
        ALU_SUB,
        ALU_SLL,
        ALU_SLT,
        ALU_SLTU,
        ALU_XOR,
        ALU_SRL,
        ALU_SRA,
        ALU_OR,
        ALU_AND,
        // M
        ALU_MUL,
        ALU_MULH,
        ALU_MULHSU,
        ALU_MULHU,
        // B
        ALU_CLZ,
        ALU_CTZ,
        ALU_CPOP,
        ALU_ROL,
        ALU_ROR,
        ALU_MIN,
        ALU_MAX,
        ALU_MINU,
        ALU_MAXU,
        ALU_BSET,
        ALU_BCLR,
        ALU_BEXT,
        // DSP
        ALU_DOTP4,
        ALU_SADD8,
        ALU_SSUB8,
        ALU_ABS,
        ALU_CLIP8,
        // F (executed by the FPU inside ALU)
        ALU_FADD,
        ALU_FSUB,
        ALU_FMIN,
        ALU_FMAX
    } alu_op_e;

    // FPU operation
    typedef enum logic [1:0] {
        FPU_MIN,
        FPU_MAX,
        FPU_ADD,
        FPU_SUB
    } fpu_op_e;

    // immediate format: Ctrl_decoder -> IMM_extend
    typedef enum logic [2:0] {
        IMM_I_TYPE,     
        IMM_S_TYPE,     
        IMM_B_TYPE,     
        IMM_U_TYPE,     
        IMM_J_TYPE,     
        IMM_Z_TYPE          // CSR zimm: {27'b0, inst[19:15]}
    } imm_type_e;

    // writable CSR index: CSR -> Ctrl_ID_EX -> Ctrl_EX_MEM -> Ctrl_MEM_WB -> WB_ctrl -> CSR
    typedef enum logic [2:0] {
        CSR_NONE,       // no CSR write (read-only / unimplemented / not a CSR write)
        CSR_MSTATUS,    // 0x300
        CSR_MIE,        // 0x304
        CSR_MTVEC,      // 0x305
        CSR_MEPC        // 0x341
    } csr_index_e;

    typedef enum logic [2:0] {
        JB_BEQ  =   3'b000,
        JB_BNE  =   3'b001,
        JB_BLT  =   3'b100,
        JB_BGE  =   3'b101,
        JB_BLTU =   3'b110,
        JB_BGEU =   3'b111
    } jb_funct3_e;

    typedef enum logic [2:0] {
        ST_SB  =   3'b000,
        ST_SH  =   3'b001,
        ST_SW  =   3'b010
    } st_funct3_e;

    typedef enum logic [2:0] {
        LD_LB   =   3'b000,
        LD_LH   =   3'b001,
        LD_LW   =   3'b010,
        LD_LBU  =   3'b100,   
        LD_LHU  =   3'b101
    } ld_funct3_e;

    // next PC select: Hazard_unit -> PC mux
    typedef enum logic [1:0] {
        PC_PLUS4        =   2'd0,       // F_pc_plus4   (sequential fetch)
        PC_JB_TARGET    =   2'd1,       // E_jb_target  (taken jump/branch)
        PC_MTVEC        =   2'd2        // mtvec_pc     (interrupt entry)
    } pc_sel_e;

    // ALU operand A select: Ctrl_decoder -> ALU A mux
    typedef enum logic [1:0] {
        ALU_A_PC        =   2'b00,      // E_pc       (AUIPC)
        ALU_A_RS1_FWD   =   2'b01,      // E_rs1_fwd
        ALU_A_ZERO      =   2'b10       // 32'b0      (LUI, CSR)
    } alu_a_sel_e;

    // ALU operand B select: Ctrl_decoder -> ALU B mux
    typedef enum logic  {
        ALU_B_IMM       =   1'b0,      // E_imm
        ALU_B_RS2_FWD   =   1'b1       // E_rs2_fwd
    } alu_b_sel_e;

    // EX result select: Ctrl_decoder -> EX result mux 
    typedef enum logic [1:0]{
        EX_ALU_OUT  =   2'd0,       // E_alu_out
        EX_JB_LINK  =   2'd1,       // E_jb_link (JAL, JALR)
        EX_CSR_DATA =   2'd2        // E_csr_data (CSR old value -> rd)
    } ex_sel_e;

    // WB data select: Ctrl_decoder -> Ctrl_ID_EX -> Ctrl_EX_MEM -> Ctrl_MEM_WB -> WB mux
    typedef enum logic {
        WB_EX_RESULT    =   1'b0,       // W_ex_result
        WB_LD_DATA      =   1'b1        // W_ld_data (LB/LH/LW/LBU/LHU, FLW)
    } wb_sel_e;

    // EX forwarding select: Forward_unit -> EX fwd mux (E_rs1_sel, E_rs2_sel)
    typedef enum logic [1:0] {
        FWD_RS_DATA     =   2'b00,      // E_rs*_data   (no forwarding)
        FWD_M_EX_RESULT =   2'b01,      // M_ex_result  (path A)
        FWD_W_WB_DATA   =   2'b10       // W_wb_data    (path B1)
    } fwd_sel_e;

    // ID bypass select: Forward_unit -> ID bypass mux (D_rs1_sel, D_rs2_sel)
    typedef enum logic {
        BYP_RF          =   1'b0,       // register file read (D_rs*_x / D_rs*_f)
        BYP_W_WB_DATA   =   1'b1        // W_wb_data    (path B2)
    } byp_sel_e;

    // CSR instruction type: Ctrl_decoder -> Ctrl_ID_EX -> CSR_unit
    // {1'b0, funct3} for CSRRx, {1'b1, ...} for counter reads
    typedef enum logic [3:0] {
        CSR_INST_NONE   =   4'b0000,    // not a CSR instruction
        CSRRW           =   4'b0001,    // csr = rs1
        CSRRS           =   4'b0010,    // csr = old | rs1
        CSRRC           =   4'b0011,    // csr = old & ~rs1
        CSRRWI          =   4'b0101,    // csr = zimm
        CSRRSI          =   4'b0110,    // csr = old | zimm
        CSRRCI          =   4'b0111,    // csr = old & ~zimm
        RDCYCLE         =   4'b1000,    // CSRRS rd, 0xC00, x0 (read only)
        RDCYCLEH        =   4'b1001,    // CSRRS rd, 0xC80, x0
        RDINSTRET       =   4'b1010,    // CSRRS rd, 0xC02, x0
        RDINSTRETH      =   4'b1011     // CSRRS rd, 0xC82, x0
    } csr_inst_e;
endpackage

`endif
