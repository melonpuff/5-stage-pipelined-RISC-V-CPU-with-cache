`ifndef __DECODER_SV__
`define __DECODER_SV__

module Decoder(
    input   logic   [31:0]  D_inst,
    output  logic   [4:0]   D_rs1_idx,
    output  logic   [4:0]   D_rs2_idx
);

assign D_rs1_idx = D_inst[19:15];
assign D_rs2_idx = D_inst[24:20];


endmodule

`endif
