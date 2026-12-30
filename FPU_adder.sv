`ifndef __FPU_ADDER_SV__
`define __FPU_ADDER_SV__

// single-cycle FP32 adder (combinational, no FSM)
// spec: inputs/results are never NaN, inf, subnormal, overflow or underflow
//       round-to-nearest, ties-to-even; exact cancellation gives +0
// FSUB uses another instance with the sign of src_B_i flipped
module FPU_adder (
    input  logic [31:0] src_A_i,
    input  logic [31:0] src_B_i,
    output logic [31:0] result_o
);

    // swap so that |x| >= |y|
    logic        swap;
    logic [31:0] x, y;
    logic        sign_x, sign_y;
    logic [7:0]  exp_x, exp_y;
    logic [23:0] mant_x, mant_y;   // hidden 1 + 23 bits, exp == 0 means zero

    assign swap   = (src_B_i[30:0] > src_A_i[30:0]);
    assign x      = swap ? src_B_i : src_A_i;
    assign y      = swap ? src_A_i : src_B_i;
    assign sign_x = x[31];
    assign sign_y = y[31];
    assign exp_x  = x[30:23];
    assign exp_y  = y[30:23];
    assign mant_x = {(exp_x != 8'd0), x[22:0]};
    assign mant_y = {(exp_y != 8'd0), y[22:0]};

    // 1. align: 27 bits = 24 mant | G | R | S
    logic [7:0]  exp_diff;
    logic [4:0]  shamt;
    logic [49:0] y_wide;
    logic [26:0] mant_x_al, mant_y_al;

    assign exp_diff  = exp_x - exp_y;
    // shifting by >= 26 moves every bit of y into the sticky part
    assign shamt     = (exp_diff > 8'd26) ? 5'd26 : exp_diff[4:0];
    assign y_wide    = {mant_y, 26'b0} >> shamt;
    assign mant_x_al = {mant_x, 3'b0};
    assign mant_y_al = {y_wide[49:24], |y_wide[23:0]};

    // 2. add / sub mantissa (|x| >= |y|, so the difference is never negative)
    logic        eff_sub;
    logic [27:0] mant_sum;

    assign eff_sub  = sign_x ^ sign_y;
    assign mant_sum = eff_sub ? ({1'b0, mant_x_al} - {1'b0, mant_y_al})
                              : ({1'b0, mant_x_al} + {1'b0, mant_y_al});

    // 3. normalize
    logic [4:0]  lz;
    logic [26:0] mant_norm;
    logic [7:0]  exp_norm;

    assign lz = f_LZC27(mant_sum[26:0]);

    always_comb begin
        if (mant_sum[27]) begin  // carry out: shift right 1, keep sticky
            mant_norm = {mant_sum[27:2], mant_sum[1] | mant_sum[0]};
            exp_norm  = exp_x + 8'd1;
        end
        else begin
            mant_norm = mant_sum[26:0] << lz;
            exp_norm  = exp_x - {3'b0, lz};
        end
    end

    // 4. round to nearest, ties to even
    logic        round_up;
    logic [24:0] mant_round;   // 1 extra bit for carry out after rounding
    logic [22:0] mant_res;
    logic [7:0]  exp_res;

    assign round_up   = mant_norm[2] & (mant_norm[1] | mant_norm[0] | mant_norm[3]);
    assign mant_round = {1'b0, mant_norm[26:3]} + {24'b0, round_up};

    always_comb begin
        if (mant_round[24]) begin  // 1.111..1 rounded up to 10.000..0
            mant_res = mant_round[23:1];
            exp_res  = exp_norm + 8'd1;
        end
        else begin
            mant_res = mant_round[22:0];
            exp_res  = exp_norm;
        end
    end

    // 5. output
    always_comb begin
        if (mant_sum == 28'd0)  // x - x gives +0; -0 + -0 stays -0 (IEEE)
            result_o = {sign_x & sign_y, 31'b0};
        else
            result_o = {sign_x, exp_res, mant_res};
    end

    // leading zero count of a 27-bit value (value is non-zero when used)
    function automatic logic [4:0] f_LZC27 (
        input logic [26:0] val
    );
        logic [4:0] cnt;
        logic       found;
        cnt   = 5'd0;
        found = 1'b0;
        for (int i = 26; i >= 0; i--) begin
            if (!found && val[i]) begin
                cnt   = 5'(26 - i);
                found = 1'b1;
            end
        end
        return cnt;
    endfunction

endmodule

`endif
