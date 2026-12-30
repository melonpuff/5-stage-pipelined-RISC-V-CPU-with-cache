`ifndef __ST_FILTER_SV__
`define __ST_FILTER_SV__

`include "CPU_pkg.sv"

module  ST_filter
    import CPU_pkg::*;
(
    input   logic   [2:0]   M_funct3,

    input   logic   [1:0]   M_ex_result_2b,
    input   logic   [31:0]  M_rs2_fwd,
    output  logic   [31:0]  dm_write_data,
    output  logic   [31:0]  dm_bit_en           // active low: 0 = write this bit
);

always_comb begin
    // default: write nothing (also covers load funct3)
    dm_write_data = M_rs2_fwd;
    dm_bit_en     = 32'hFFFF_FFFF;

    case(M_funct3)
        ST_SB: begin
            dm_write_data = {4{M_rs2_fwd[7:0]}};
            case(M_ex_result_2b)
                2'b00: dm_bit_en = 32'hFFFF_FF00;
                2'b01: dm_bit_en = 32'hFFFF_00FF;
                2'b10: dm_bit_en = 32'hFF00_FFFF;
                2'b11: dm_bit_en = 32'h00FF_FFFF;
            endcase
        end
        ST_SH: begin                            
            dm_write_data = {2{M_rs2_fwd[15:0]}};
            case(M_ex_result_2b[1])
                1'b0: dm_bit_en = 32'hFFFF_0000;
                1'b1: dm_bit_en = 32'h0000_FFFF;
            endcase
        end
        ST_SW: begin                            
            dm_bit_en = 32'h0000_0000;
        end
        default: ;
    endcase
end
endmodule

`endif
