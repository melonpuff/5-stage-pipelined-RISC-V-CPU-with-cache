`ifndef __IM_CTRL_SV__
`define __IM_CTRL_SV__

module IM_ctrl (
    input   logic   clk,
    input   logic   rst,

    input   logic   wfi_hold,
    input   logic   fetch_en,
    input   logic   im_valid,
    input   logic   jb_flush,
    output  logic   im_req,
    output  logic   im_drop,
    output  logic   im_idle

);
typedef enum logic [1:0] {
    IDLE    =   2'b00,
    WAIT    =   2'b01,
    DROP    =   2'b10
} im_ctrl_state_e;

im_ctrl_state_e CS, NS;

always_ff@(posedge clk) begin
    if(rst) CS  <=  IDLE;
    else    CS  <=  NS;
end

always_comb begin
    im_req  =   1'b0;
    im_drop =   1'b0;
    NS      =   CS;
    case(CS)
        IDLE: begin
            im_idle     =   1'b1;
            if(fetch_en & ~rst)    begin
                im_req  =   1'b1;
                NS      =   WAIT;
            end
            else begin
                im_req  =   1'b0;
                NS      =   IDLE;
            end
        end
        WAIT: begin
            im_req  =   1'b0;
            im_idle =   1'b0;
            if(im_valid)        NS =   IDLE;
            // the fetch in flight is on the wrong path and cannot be cancelled
            else if(jb_flush | wfi_hold)   NS =   DROP;
            else                NS =   WAIT;
        end
        DROP: begin
            // no new req until the wrong-path fetch returns, then discard it
            im_req  =   1'b0;
            im_idle =   1'b0;
            if(im_valid) begin
                im_drop =   1'b1;
                NS      =   IDLE;
            end
            else         NS =   DROP;
        end
        default: NS =   IDLE;
    endcase
end

endmodule

`endif
