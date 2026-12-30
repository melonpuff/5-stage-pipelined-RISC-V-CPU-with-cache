`ifndef __CSR_SV__
`define __CSR_SV__

`include "CPU_pkg.sv"

module CSR 
    import CPU_pkg::*;
(
    input   logic               clk,
    input   logic               rst,

    // datapath
    input   logic               external_irq,
    input   logic       [31:0]  D_inst,
    input   csr_index_e         W_csr_windex,
    input   logic       [31:0]  W_csr_new_data,     // new value from CSR_unit (EX), written in WB
    input   logic       [31:0]  E_pc,               // from Reg_ID_EX
    output  logic       [31:0]  D_csr_data,         // old value, read in ID
    output  logic               irq_pending,        // MIE & MEIE & MEIP, to WFI_ctrl
    output  logic       [31:0]  mtvec_pc,           // ISR entry, to PC mux
    output  logic       [31:0]  mepc_pc,            // IRQ end, jump back, to JB_unit

    // control
    input   logic               W_instret_inc,
    input   logic               wfi_pc_we,          // from WFI_ctrl: save WFI PC + 4
    input   logic               trap_enter,          // from WFI_ctrl: interrupt entry
    input   logic               W_mret
);

logic   [63:0]  cycle;      // clk count
logic   [63:0]  instret;    // retired instr count

logic   [1:0]   mstatus;    // {MPIE[7], MIE[3]}
logic           mie;        // [11] MEIE
logic   [29:0]  mtvec;      // [31:2] BASE
logic   [29:0]  mepc;       // [31:2]
logic           mip;        // [11] MEIP

logic   [29:0]  wfi_pc;
assign  mip = external_irq;
assign  mtvec_pc = {mtvec, 2'b00};
assign  irq_pending = mstatus[0] & mie & mip;
assign  mepc_pc = {mepc, 2'b00};
// write
always_ff @(posedge clk) begin
    if(rst) begin
        cycle   <= 64'b0;
        instret <= 64'b0;
        mstatus <= 2'b0;
        mie     <= 1'b0;
        mtvec   <= 30'b0;
        mepc    <= 30'b0;
        wfi_pc  <= 30'b0;
    end
    else begin
        cycle   <=  cycle + 64'd1;
        if(W_instret_inc) instret <= instret + 64'd1;

        case(W_csr_windex)
            CSR_MSTATUS: begin
                mstatus[0] <= W_csr_new_data[3];
                mstatus[1] <= W_csr_new_data[7];
            end
            CSR_MIE:     mie   <= W_csr_new_data[11];
            CSR_MTVEC:   mtvec <= W_csr_new_data[31:2];
            CSR_MEPC:    mepc  <= W_csr_new_data[31:2];
            default: ;
        endcase

        if (wfi_pc_we)  wfi_pc <= E_pc[31:2] + 30'd1;   
        if (trap_enter) begin                   // after the case: wins over a CSR write
            mstatus[1] <=  mstatus[0];              // MPIE <- MIE
            mstatus[0] <=  1'b0;                    // MIE  <- 0
            mepc       <=  wfi_pc;                  // WFI PC + 4
        end
        if (W_mret) begin
            mstatus[0] <= mstatus[1];    // MIE  <- MPIE
            mstatus[1] <= 1'b1;          // MPIE <- 1
        end
    end

   

end

// read
always_comb begin
    case(D_inst[31:20]) 
        12'hC00: D_csr_data = cycle[31:0];
        12'hC80: D_csr_data = cycle[63:32];
        12'hC02: D_csr_data = instret[31:0];
        12'hC82: D_csr_data = instret[63:32];

        12'h300: D_csr_data = {24'b0, mstatus[1], 3'b0, mstatus[0], 3'b0};
        12'h304: D_csr_data = {20'b0, mie, 11'b0};
        12'h305: D_csr_data = {mtvec, 2'b00};
        12'h341: D_csr_data = {mepc,  2'b00};
        12'h344: D_csr_data = {20'b0, mip, 11'b0};
        default: D_csr_data = 32'b0;
    endcase
end

endmodule

`endif
