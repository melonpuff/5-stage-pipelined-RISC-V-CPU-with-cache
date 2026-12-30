`ifndef __FPU_SV__
`define __FPU_SV__

`include "CPU_pkg.sv"

// single-cycle FPU (combinational, no FSM)
// FADD / FSUB share one adder, FMIN / FMAX share one comparator
module FPU
    import CPU_pkg::*;
(
    input  fpu_op_e     FPU_op,
    input  logic [31:0] src_A_i,
    input  logic [31:0] src_B_i,
    output logic [31:0] result_o
);

logic [31:0] add_res, comp_res;
logic [31:0] adder_B;
logic        is_max;

// a - b = a + (-b)
assign adder_B = {src_B_i[31] ^ (FPU_op == FPU_SUB), src_B_i[30:0]};
assign is_max  = (FPU_op == FPU_MAX);

FPU_adder FPU_adder(
    .src_A_i (src_A_i),
    .src_B_i (adder_B),
    .result_o(add_res)
);
FPU_comp FPU_comp(
    .is_max_i(is_max),
    .src_A_i (src_A_i),
    .src_B_i (src_B_i),
    .result_o(comp_res)
);

always_comb begin
    case (FPU_op)
        FPU_MIN:    result_o = comp_res;
        FPU_MAX:    result_o = comp_res;
        FPU_ADD:    result_o = add_res;
        FPU_SUB:    result_o = add_res;
        default:    result_o = 32'd0;
    endcase
end

endmodule

`endif
