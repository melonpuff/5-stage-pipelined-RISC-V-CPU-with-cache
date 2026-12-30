`ifndef __LD_FILTER_SV__
`define __LD_FILTER_SV__

`include "CPU_pkg.sv"

module  LD_filter
    import  CPU_pkg::*;
(
    input   logic   [2:0]   M_funct3,

    input   logic   [1:0]   M_ex_result_2b,
    input   logic   [31:0]  dm_read_data,
    output  logic   [31:0]  M_ld_data
);
    logic   [31:0]  dm_read_data_shift;
    
    always_comb begin
        case(M_funct3)
            LD_LB: begin
                dm_read_data_shift = dm_read_data >> {M_ex_result_2b, 3'b0};
                M_ld_data = {{24{dm_read_data_shift[7]}}, dm_read_data_shift[7:0]};
            end
            LD_LH: begin
                dm_read_data_shift = dm_read_data >> {M_ex_result_2b[1], 4'b0};
                M_ld_data = {{16{dm_read_data_shift[15]}}, dm_read_data_shift[15:0]};
            end
            LD_LW: begin
                dm_read_data_shift = dm_read_data;
                M_ld_data = dm_read_data;
            end 
            LD_LBU: begin
                dm_read_data_shift = dm_read_data >> {M_ex_result_2b, 3'b0};
                M_ld_data = {24'b0, dm_read_data_shift[7:0]};
            end
            LD_LHU: begin
                dm_read_data_shift = dm_read_data >> {M_ex_result_2b[1], 4'b0};
                M_ld_data = {16'b0, dm_read_data_shift[15:0]};
            end
            default: begin
                dm_read_data_shift = dm_read_data;
                M_ld_data = dm_read_data;        
            end
        endcase
    end

endmodule

`endif
