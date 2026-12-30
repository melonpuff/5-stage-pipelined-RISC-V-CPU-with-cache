`ifndef __ALU_INT_SV__
`define __ALU_INT_SV__

`include "CPU_pkg.sv"

module ALU_int
    import CPU_pkg::*;
(
    input  alu_op_e     ALU_op,
    input  logic [31:0] src_A_i,
    input  logic [31:0] src_B_i,
    output logic [31:0] result_o
);

    logic   [32:0]  mul_a;
    logic   [32:0]  mul_b;
    logic           a_sign;
    logic           b_sign;
    logic   [65:0]  mul_product;

    // one 33x33 signed multiplier for MUL / MULH / MULHSU / MULHU:
    // bit 32 is the sign bit for a signed operand and 0 for an unsigned one
    assign a_sign = (ALU_op == ALU_MULH | ALU_op == ALU_MULHSU) & src_A_i[31];
    assign b_sign = (ALU_op == ALU_MULH) & src_B_i[31];
    assign mul_a = {a_sign, src_A_i};
    assign mul_b = {b_sign, src_B_i};
    assign mul_product = $signed(mul_a) * $signed(mul_b);

    always_comb begin
        result_o = 32'd0;
        case(ALU_op)
            ALU_ADD: result_o = src_A_i + src_B_i;
            ALU_SUB: result_o = src_A_i - src_B_i;
            ALU_SLL: result_o = src_A_i << src_B_i[4:0];
            ALU_SLT: result_o = ($signed(src_A_i) < $signed(src_B_i))? 32'd1 : 32'd0;
            ALU_SLTU: result_o = (src_A_i < src_B_i)? 32'd1 : 32'd0;
            ALU_XOR: result_o = src_A_i ^ src_B_i;
            ALU_SRL: result_o = src_A_i >> src_B_i[4:0];
            ALU_SRA: result_o = $signed(src_A_i) >>> src_B_i[4:0];
            ALU_OR: result_o = src_A_i | src_B_i;
            ALU_AND: result_o = src_A_i & src_B_i;
            ALU_MUL: result_o = mul_product[31:0];
            ALU_MULH: result_o = mul_product[63:32];
            ALU_MULHSU: result_o = mul_product[63:32];
            ALU_MULHU: result_o = mul_product[63:32];
            ///////////
            ALU_CLZ: result_o = {26'b0, f_CLZ(src_A_i)};
            ALU_CTZ: result_o = {26'b0, f_CTZ(src_A_i)};
            ALU_CPOP: result_o = {26'b0, f_CPOP(src_A_i)};
            ALU_ROL: result_o = f_ROL(src_A_i, src_B_i[4:0]);
            ALU_ROR: result_o = f_ROR(src_A_i, src_B_i[4:0]);
            ALU_MIN: result_o = ($signed(src_A_i) < $signed(src_B_i))? src_A_i: src_B_i;
            ALU_MAX: result_o = ($signed(src_A_i) > $signed(src_B_i))? src_A_i: src_B_i;
            ALU_MINU: result_o = (src_A_i < src_B_i)? src_A_i: src_B_i;
            ALU_MAXU: result_o = (src_A_i > src_B_i)? src_A_i: src_B_i;
            ALU_BSET: result_o = src_A_i | (32'd1 << src_B_i[4:0]); // set Kth bit to 1
            ALU_BCLR: result_o = src_A_i & ~(32'd1 << src_B_i[4:0]); // set Kth bit to 0
            ALU_BEXT: result_o = (src_A_i >> src_B_i[4:0]) & 32'd1;
            ///////////
            ALU_DOTP4: result_o = f_DOTP4(src_A_i, src_B_i);
            ALU_SADD8: result_o = f_SADD8(src_A_i, src_B_i);
            ALU_SSUB8: result_o = f_SSUB8(src_A_i, src_B_i);
            ALU_ABS: begin
                result_o = (src_A_i == 32'h8000_0000) ? 32'h7FFF_FFFF :
                            (($signed(src_A_i) < 32'sd0) ? - $signed(src_A_i) : src_A_i);
            end// ABS
            ALU_CLIP8: begin
                result_o = ($signed(src_A_i) > 32'sd127) ? 32'sd127 :
                            ($signed(src_A_i) < -32'sd128) ? -32'sd128 : $signed(src_A_i);
            end// CLIP8
            default: result_o = 32'd0;
        endcase
    end//always

    // note: locals are declared first and assigned in the body
    // (no declaration initializers, which some synthesis tools treat as static)

/*
    1011 = 11
    sum by every bits

*/
    function automatic logic [5:0] f_CLZ (
        input logic [31:0] src_A_i
        );

        logic [5:0] zeros;
        logic [31:0] a;
        zeros = 6'b0;
        a = src_A_i;
        if(a == 32'b0) return 6'd32;

        if(a[31:16] == 16'b0) begin
            zeros[4] = 1'b1;
            a = a << 16;
        end
        if(a[31:24] == 8'b0) begin
            zeros[3] = 1'b1;
            a = a << 8;
        end
        if(a[31:28] == 4'b0) begin
            zeros[2] = 1'b1;
            a = a << 4;
        end
        if(a[31:30] == 2'b0) begin
            zeros[1] = 1'b1;
            a = a << 2;
        end
        if (a[31] == 1'b0) begin
            zeros[0] = 1'b1;
        end

        return zeros;

    endfunction


    function automatic logic [5:0] f_CTZ (
        input logic [31:0] src_A_i
    );
        logic [5:0] zeros;
        logic [31:0] a;
        zeros = 6'b0;
        a = src_A_i;
        if(a == 32'b0) return 6'd32;

        if(a[15:0] == 16'b0) begin
            zeros[4] = 1'b1;
            a = a >> 16;
        end
        if(a[7:0] == 8'b0) begin
            zeros[3] = 1'b1;
            a = a >> 8;
        end
        if(a[3:0] == 4'b0) begin
            zeros[2] = 1'b1;
            a = a >> 4;
        end
        if(a[1:0] == 2'b0) begin
            zeros[1] = 1'b1;
            a = a >> 2;
        end
        if(a[0] == 1'b0) begin
            zeros[0] = 1'b1;
        end
        return zeros;
    endfunction

    function automatic logic [5:0] f_CPOP (
        input logic [31:0] src_A_i
    );
        logic [5:0] ones;
        ones = 6'd0;
        for (int i = 0; i < 32; ++ i) begin
            ones += src_A_i[i];
        end
        return ones;
    endfunction

    // rotate on {A, A}: the bits shifted out on one side re-enter on the other
    function automatic logic [31:0] f_ROL (
        input logic [31:0] src_A_i,
        input logic [4:0] src_B_i_5
    );
        logic [63:0] dbl;
        dbl = {src_A_i, src_A_i} << src_B_i_5;
        return dbl[63:32];

    endfunction

    function automatic logic[31:0] f_ROR (
        input logic [31:0] src_A_i,
        input logic [4:0] src_B_i_5
    );
        logic [63:0] dbl;
        dbl = {src_A_i, src_A_i} >> src_B_i_5;
        return dbl[31:0];

    endfunction


    function automatic logic [31:0] f_DOTP4 (
        input logic [31:0] src_A_i,
        input logic [31:0] src_B_i
    );
        logic signed [7:0] a0, a1, a2, a3;
        logic signed [7:0] b0, b1, b2, b3;
        logic signed [15:0] pro_0, pro_1, pro_2, pro_3;

        a0 = src_A_i[7:0];
        a1 = src_A_i[15:8];
        a2 = src_A_i[23:16];
        a3 = src_A_i[31:24];

        b0 = src_B_i[7:0];
        b1 = src_B_i[15:8];
        b2 = src_B_i[23:16];
        b3 = src_B_i[31:24];

        pro_0 = a0 * b0;
        pro_1 = a1 * b1;
        pro_2 = a2 * b2;
        pro_3 = a3 * b3;
        return pro_0 + pro_1 + pro_2 + pro_3;

    endfunction

    function automatic logic [31:0] f_SADD8 (
        input logic [31:0] src_A_i,
        input logic [31:0] src_B_i
    );
        logic signed [7:0] a0, a1, a2, a3;
        logic signed [7:0] b0, b1, b2, b3;

        logic signed [7:0] sum0;
        logic signed [7:0] sum1;
        logic signed [7:0] sum2;
        logic signed [7:0] sum3;

        logic signed [8:0] pre_sum0;
        logic signed [8:0] pre_sum1;
        logic signed [8:0] pre_sum2;
        logic signed [8:0] pre_sum3;

        a0 = src_A_i[7:0];
        a1 = src_A_i[15:8];
        a2 = src_A_i[23:16];
        a3 = src_A_i[31:24];

        b0 = src_B_i[7:0];
        b1 = src_B_i[15:8];
        b2 = src_B_i[23:16];
        b3 = src_B_i[31:24];

        // sat8 add, use 9 bits first
        pre_sum0 = {a0[7], a0} + {b0[7], b0}; // sign extend by hand
        if (pre_sum0 > 9'sd127) sum0 = 8'sd127;
        else if (pre_sum0 < -9'sd128) sum0 = -8'sd128;
        else sum0 = pre_sum0[7:0];

        pre_sum1 = {a1[7], a1} + {b1[7], b1}; // sign extend by hand
        if (pre_sum1 > 9'sd127) sum1 = 8'sd127;
        else if (pre_sum1 < -9'sd128) sum1 = -8'sd128;
        else sum1 = pre_sum1[7:0];

        pre_sum2 = {a2[7], a2} + {b2[7], b2}; // sign extend by hand
        if (pre_sum2 > 9'sd127) sum2 = 8'sd127;
        else if (pre_sum2 < -9'sd128) sum2 = -8'sd128;
        else sum2 = pre_sum2[7:0];

        pre_sum3 = {a3[7], a3} + {b3[7], b3}; // sign extend by hand
        if (pre_sum3 > 9'sd127) sum3 = 8'sd127;
        else if (pre_sum3 < -9'sd128) sum3 = -8'sd128;
        else sum3 = pre_sum3[7:0];

        return {sum3, sum2, sum1, sum0};

    endfunction

    function automatic logic [31:0] f_SSUB8 (
        input logic [31:0] src_A_i,
        input logic [31:0] src_B_i
    );
        logic signed [7:0] a0, a1, a2, a3;
        logic signed [7:0] b0, b1, b2, b3;

        logic signed [7:0] sub0;
        logic signed [7:0] sub1;
        logic signed [7:0] sub2;
        logic signed [7:0] sub3;

        logic signed [8:0] pre_sub0;
        logic signed [8:0] pre_sub1;
        logic signed [8:0] pre_sub2;
        logic signed [8:0] pre_sub3;

        a0 = src_A_i[7:0];
        a1 = src_A_i[15:8];
        a2 = src_A_i[23:16];
        a3 = src_A_i[31:24];

        b0 = src_B_i[7:0];
        b1 = src_B_i[15:8];
        b2 = src_B_i[23:16];
        b3 = src_B_i[31:24];

        // sat8 sub, use 9 bits first
        pre_sub0 = {a0[7], a0} - {b0[7], b0}; // sign extend by hand
        if (pre_sub0 > 9'sd127) sub0 = 8'sd127;
        else if (pre_sub0 < -9'sd128) sub0 = -8'sd128;
        else sub0 = pre_sub0[7:0];

        pre_sub1 = {a1[7], a1} - {b1[7], b1}; // sign extend by hand
        if (pre_sub1 > 9'sd127) sub1 = 8'sd127;
        else if (pre_sub1 < -9'sd128) sub1 = -8'sd128;
        else sub1 = pre_sub1[7:0];

        pre_sub2 = {a2[7], a2} - {b2[7], b2}; // sign extend by hand
        if (pre_sub2 > 9'sd127) sub2 = 8'sd127;
        else if (pre_sub2 < -9'sd128) sub2 = -8'sd128;
        else sub2 = pre_sub2[7:0];

        pre_sub3 = {a3[7], a3} - {b3[7], b3}; // sign extend by hand
        if (pre_sub3 > 9'sd127) sub3 = 8'sd127;
        else if (pre_sub3 < -9'sd128) sub3 = -8'sd128;
        else sub3 = pre_sub3[7:0];

        return {sub3, sub2, sub1, sub0};

    endfunction


endmodule

`endif
