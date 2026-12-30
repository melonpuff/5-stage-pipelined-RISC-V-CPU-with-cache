`ifndef __ALU_SV__
`define __ALU_SV__

`include "CPU_pkg.sv"

// EX-stage execution unit: integer ALU and FPU side by side,
// the result is picked by whether E_alu_op is a floating-point op
module ALU
    import  CPU_pkg::*;
(
    input   alu_op_e        E_alu_op,

    input   logic   [31:0]  E_alu_a,
    input   logic   [31:0]  E_alu_b,
    output  logic   [31:0]  E_alu_out
);

logic   [31:0]  int_res;
logic   [31:0]  fp_res;
logic           is_fp;
fpu_op_e        fpu_op;

ALU_int u_ALU_int (
    .ALU_op     (E_alu_op),
    .src_A_i    (E_alu_a),
    .src_B_i    (E_alu_b),
    .result_o   (int_res)
);

FPU u_FPU (
    .FPU_op     (fpu_op),
    .src_A_i    (E_alu_a),
    .src_B_i    (E_alu_b),
    .result_o   (fp_res)
);

// map the ALU op onto the FPU op
always_comb begin
    is_fp   = 1'b1;
    fpu_op  = FPU_ADD;
    case (E_alu_op)
        ALU_FADD: fpu_op = FPU_ADD;
        ALU_FSUB: fpu_op = FPU_SUB;
        ALU_FMIN: fpu_op = FPU_MIN;
        ALU_FMAX: fpu_op = FPU_MAX;
        default:  is_fp  = 1'b0;
    endcase
end

assign E_alu_out = is_fp ? fp_res : int_res;

endmodule

`endif
