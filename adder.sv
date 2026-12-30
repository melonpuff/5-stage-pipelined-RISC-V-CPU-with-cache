`ifndef __ADDER_SV__
`define __ADDER_SV__

module adder(
    input   logic   [31:0]  in0_i,
    input   logic   [31:0]  in1_i,
    output  logic   [31:0]  out_o
);

assign out_o = in0_i + in1_i;

endmodule

`endif
