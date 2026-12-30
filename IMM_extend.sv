`ifndef __IMM_EXTEND_SV__
`define __IMM_EXTEND_SV__

`include "CPU_pkg.sv"

module IMM_extend
    import CPU_pkg::*;
(
    input   imm_type_e      D_imm_type,

    input   logic   [31:0]  D_inst,
    output  logic   [31:0]  D_imm_ext
);

always_comb begin
    case(D_imm_type)
        // imm[11:0] = inst[31:20]
        IMM_I_TYPE: D_imm_ext = {{20{D_inst[31]}}, D_inst[31:20]}; 
        // imm[11:5] = inst[31:25], imm[4:0] = inst[11:7]
        IMM_S_TYPE: D_imm_ext = {{20{D_inst[31]}}, D_inst[31:25], D_inst[11:7]};
        // imm[12|10:5|4:1|11] = inst[31|30:25|11:8|7], imm[0] = 0
        IMM_B_TYPE: D_imm_ext = {{19{D_inst[31]}}, D_inst[31], D_inst[7], D_inst[30:25], D_inst[11:8], 1'b0};
        // imm[31:12] = inst[31:12], low 12 bits = 0
        IMM_U_TYPE: D_imm_ext = {D_inst[31:12], 12'b0};
        // imm[20|10:1|11|19:12] = inst[31|30:21|20|19:12], imm[0] = 0
        IMM_J_TYPE: D_imm_ext = {{11{D_inst[31]}}, D_inst[31], D_inst[19:12], D_inst[20], D_inst[30:21], 1'b0};
        // zimm[4:0] = inst[19:15], zero-extended (CSRRWI / CSRRSI / CSRRCI)
        IMM_Z_TYPE: D_imm_ext = {27'b0, D_inst[19:15]};
        default:    D_imm_ext = 32'd0;
    endcase
end

endmodule

`endif
