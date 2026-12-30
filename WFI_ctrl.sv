`ifndef __WFI_CTRL_SV__
`define __WFI_CTRL_SV__

module WFI_ctrl (
    input   logic   clk, rst,

    input   logic   D_valid, D_is_wfi,      
    input   logic   E_valid, E_is_wfi,      
    input   logic   W_valid, W_is_wfi,      
    input   logic   im_idle,                
    input   logic   irq_pending,            

    output  logic   wfi_hold,               
    output  logic   wfi_pc_we,              
    output  logic   wfi_sleep,              
    output  logic   trap_enter              
);

typedef enum logic [1:0] {
    RUN,        
    DRAIN,      
    SLEEP       // wfi_sleep = 1, wait for an enabled IRQ
} wfi_state_e;

wfi_state_e CS, NS;
logic       wfi_retired;                    // WFI has left WB while in DRAIN

always_ff @(posedge clk) begin
    if (rst) begin
        CS          <=  RUN;
        wfi_retired <=  1'b0;
    end
    else begin
        CS          <=  NS;
        if (CS != DRAIN) wfi_retired <=  1'b0;
        else if (W_valid & W_is_wfi) wfi_retired <=  1'b1;
    end
end

always_comb begin
    NS          =   CS;
    wfi_pc_we   =   1'b0;
    trap_enter  =   1'b0;

    case (CS)
        RUN: begin
            if (E_valid & E_is_wfi) begin
                wfi_pc_we   =   1'b1;
                NS          =   DRAIN;
            end
        end
        DRAIN: begin
            if ((wfi_retired | (W_valid & W_is_wfi)) & im_idle)
                NS          =   SLEEP;
        end
        SLEEP: begin
            if (irq_pending) begin
                trap_enter  =   1'b1;
                NS          =   RUN;
            end
        end
        default: NS = RUN;
    endcase
end


assign wfi_hold  = (D_valid & D_is_wfi) | (CS != RUN);
assign wfi_sleep = (CS == SLEEP);

endmodule

`endif
