`ifndef __CSR_UNIT_SV__
`define __CSR_UNIT_SV__

`include "CPU_pkg.sv"

module CSR_unit 
    import CPU_pkg::*;
(
    // control
    input   csr_inst_e      E_csr_inst,

    // datapath
    input   logic   [31:0]  E_csr_data,         // old CSR value
    input   logic   [31:0]  E_rs1_fwd,          // rs1 (register version)
    input   logic   [31:0]  E_imm,              // zimm, zero-extended (immediate version)

    output  logic   [31:0]  E_csr_new_data      // new CSR value -> Reg_EX_MEM
);

always_comb begin
    case(E_csr_inst) 
        CSRRW:   E_csr_new_data = E_rs1_fwd;
        CSRRS:   E_csr_new_data = E_csr_data |  E_rs1_fwd;
        CSRRC:   E_csr_new_data = E_csr_data & ~E_rs1_fwd;
        CSRRWI:  E_csr_new_data = E_imm;
        CSRRSI:  E_csr_new_data = E_csr_data |  E_imm;
        CSRRCI:  E_csr_new_data = E_csr_data & ~E_imm;
        default: E_csr_new_data = E_csr_data;
    endcase
end

endmodule

`endif
