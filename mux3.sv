`ifndef __MUX3_SV__
`define __MUX3_SV__

module mux3(
    input   logic   [31:0]  in0_i,
    input   logic   [31:0]  in1_i,
    input   logic   [31:0]  in2_i,
    input   logic   [1:0]   sel,
    output  logic   [31:0]  out_o
);

always_comb begin
    case(sel)
        2'd0:    out_o = in0_i;
        2'd1:    out_o = in1_i;
        2'd2:    out_o = in2_i;
        default: out_o = in0_i;     // sel = 3 is unused
    endcase
end

endmodule

`endif
