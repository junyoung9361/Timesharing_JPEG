module concat #(
    parameter IWIDTH      = 8,
    parameter CONCAT_NUM  = 8
)(
    input                           i_cc_clk,
    input                           i_cc_reset,

    input                           i_cc_s_valid,
    input  [IWIDTH-1:0]             i_cc_s_data,
    output [CONCAT_NUM*IWIDTH-1:0]  o_cc_m_data,
    output                          o_cc_m_valid
);
    localparam CNT_WIDTH = 3;

    reg [CONCAT_NUM*IWIDTH-1:0]     r_shift_reg;  
    reg [CNT_WIDTH-1:0]             count;            
    reg                             r_valid;

    always @ (posedge i_cc_clk, negedge i_cc_reset) begin
        if (!i_cc_reset)
            r_shift_reg <= 0;
        else if (i_cc_s_valid) 
            r_shift_reg <= {r_shift_reg[(CONCAT_NUM-1)*IWIDTH-1:0], i_cc_s_data};
    end

    always @ (posedge i_cc_clk, negedge i_cc_reset) begin
        if (!i_cc_reset)
            count <= 0;
        else if (i_cc_s_valid)
            count <= count + {{(CNT_WIDTH-1){1'b0}}, 1'b1};
    end

    always @ (posedge i_cc_clk, negedge i_cc_reset) begin
        if (!i_cc_reset)
            r_valid <= 0;
        else
            r_valid <= (i_cc_s_valid && (count == {(CNT_WIDTH){1'b1}}));
    end

    assign o_cc_m_data  = r_shift_reg;
    assign o_cc_m_valid = r_valid;

endmodule
