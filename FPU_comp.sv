`ifndef __FPU_COMP_SV__
`define __FPU_COMP_SV__

// single-cycle FP32 min / max (combinational, no FSM)
// is_max_i = 0: FMIN, is_max_i = 1: FMAX
module FPU_comp (
    input  logic        is_max_i,
    input  logic [31:0] src_A_i,
    input  logic [31:0] src_B_i,
    output logic [31:0] result_o
);

    logic sign_a, sign_b;
    logic mag_a_lt_b, mag_b_lt_a;
    logic a_lt_b;

    assign sign_a     = src_A_i[31];
    assign sign_b     = src_B_i[31];
    // exp and mantissa are adjacent, so {exp, mant} compares the magnitude
    assign mag_a_lt_b = (src_A_i[30:0] < src_B_i[30:0]);
    assign mag_b_lt_a = (src_B_i[30:0] < src_A_i[30:0]);

    always_comb begin
        if (sign_a != sign_b) a_lt_b = sign_a;      // the negative one is smaller
        else if (!sign_a)     a_lt_b = mag_a_lt_b;  // both positive
        else                  a_lt_b = mag_b_lt_a;  // both negative
    end

    // a == b: either one is correct, return a
    assign result_o = (a_lt_b ^ is_max_i) ? src_A_i : src_B_i;

endmodule

`endif
