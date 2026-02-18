module pe
#(
    parameter IWIDTH = 12
)
(
    input                          i_clk,
    input                          i_reset,
    input                          i_sel,
    input      signed [IWIDTH-1:0] i_row,
    input      signed [IWIDTH-1:0] i_col,
    output reg signed [IWIDTH-1:0] o_row,
    output reg signed [IWIDTH-1:0] o_col
);
    reg  signed [IWIDTH-1:0] r_data;
    wire signed [IWIDTH-1:0] w_data;

    always@(posedge i_clk) begin
        if(!i_reset)
            r_data <= {IWIDTH{1'b0}};
        else
            r_data <= w_data;
    end

    // input mux
    assign w_data = (i_sel == 1'b0) ? i_row : i_col;

    // output demux
    always@(*) begin
        if(i_sel) begin
            o_row = {IWIDTH{1'b0}};
            o_col = r_data;
        end else begin
            o_row = r_data;
            o_col = {IWIDTH{1'b0}};
        end
    end

endmodule