`ifndef __DM_CTRL_SV__
`define __DM_CTRL_SV__

module DM_ctrl (
    input   logic   clk,
    input   logic   rst,

    input   logic   dm_valid,
    input   logic   M_valid,
    input   logic   M_mem_read,
    input   logic   M_mem_write,
    output  logic   dm_req,
    output  logic   dm_WEB,
    output  logic   M_stall
);
typedef enum logic {
    IDLE    =   1'b0,
    WAIT    =   1'b1
} dm_ctrl_state_e;

dm_ctrl_state_e CS, NS;


always_ff@(posedge clk) begin
    if(rst) CS  <=  IDLE;
    else    CS  <=  NS;
end

always_comb begin
    case(CS) 
        IDLE: begin
            dm_req  =   1'b0;
            dm_WEB  =   1'b1;
            M_stall =   1'b0;
            NS      =   IDLE;
            if(M_valid & M_mem_read & (~rst)) begin
                dm_req  =   1'b1;
                dm_WEB  =   1'b1;
                M_stall =   1'b1;
                NS      =   WAIT;
            end
            else if(M_valid & M_mem_write & (~rst)) begin
                dm_req  =   1'b1;
                dm_WEB  =   1'b0;
                M_stall =   1'b1;
                NS      =   WAIT;
            end
        end
        WAIT: begin
            dm_req  =   1'b0;
            dm_WEB  =   1'b1;
            M_stall =   1'b1;
            NS      =   WAIT;
            if(dm_valid) begin
                M_stall =   1'b0;
                NS      =   IDLE;
            end
        end 
    endcase
    
end

endmodule

`endif
