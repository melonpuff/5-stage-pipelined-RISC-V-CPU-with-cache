`ifndef __CTRL_IF_ID_SV__
`define __CTRL_IF_ID_SV__

module Ctrl_IF_ID (
    input   logic   clk,
    input   logic   rst,

    input   logic   D_stall,
    input   logic   if_id_we,
    input   logic   jb_flush,
    output  logic   D_valid
);
always_ff @( posedge clk ) begin
    if (rst)            D_valid <=  1'b0;
    else if (jb_flush)  D_valid <=  1'b0;   // wrong-path instruction in ID
    else if (if_id_we)  D_valid <=  1'b1;
    else if (!D_stall)  D_valid <=  1'b0;
end
endmodule

`endif
