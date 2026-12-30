`ifndef __MUX2_SV__
`define __MUX2_SV__

module mux2(
    input   logic   [31:0]  in0_i,
    input   logic   [31:0]  in1_i,
    input   logic           sel,
    output  logic   [31:0]  out_o
);

always_comb begin
    case(sel)
        1'b0:    out_o = in0_i;
        1'b1:    out_o = in1_i;
        default: out_o = in0_i;
    endcase
end

endmodule

`endif
