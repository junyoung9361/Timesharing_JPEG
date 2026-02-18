module TPmem_sys
#( 
    parameter IWIDTH = 12
)
(  
    input 	                  i_tp_clk, 
    input	                  i_tp_reset,
    // Slave Interface
    input                     i_tp_s_valid,
    input  [8*IWIDTH-1:0]     i_tp_s_data,  // DCT -> TP
    // Master Interface
    output                    o_tp_m_valid,
    output [8*IWIDTH-1:0]     o_tp_m_data   // TP -> Output SRAM or DCT
);

    localparam S_IDLE = 2'b00;
    localparam S_RUN  = 2'b01;
    localparam S_DONE = 2'b10;

    reg [1:0] cs;
    reg [1:0] ns;
    reg [2:0] r_cnt;
    reg       r_sel;

    always@(posedge i_tp_clk) begin
        if(!i_tp_reset)
            cs <= S_IDLE;
        else
            cs <= ns;
    end

    always@(*) begin
        case(cs)
            S_IDLE  : ns = (i_tp_s_valid)  ? S_RUN  : S_IDLE;
            S_RUN   : ns = (r_cnt == 3'd7) ? S_DONE : S_RUN;
            S_DONE  : ns = (r_cnt == 3'd7 && i_tp_s_valid == 1'b0) ? S_IDLE : S_DONE;
            default : ns = S_IDLE;
        endcase
    end

    always@(posedge i_tp_clk) begin
        if(!i_tp_reset)
            r_cnt <= 3'b0;
        else if(i_tp_s_valid || cs == S_DONE)
            r_cnt <= r_cnt + 1'b1;
        else
            r_cnt <= r_cnt;
    end

    always@(posedge i_tp_clk) begin
        if(!i_tp_reset)
            r_sel <= 3'b0;
        else if(r_cnt == 3'd7)
            r_sel <= ~r_sel;
        else
            r_sel <= r_sel;
    end

    wire signed [IWIDTH-1:0] w_row [0:7][0:8];
    wire signed [IWIDTH-1:0] w_col [0:8][0:7];

    genvar i ,j;

    // Input mux
    generate
        for(i =0; i < 8; i = i +1) begin : input_mux_loop
            assign w_row[7-i][0]  = (r_sel == 1'b0) ? i_tp_s_data[i*IWIDTH+IWIDTH-1:i*IWIDTH] : {IWIDTH{1'b0}};
            assign w_col[8][i]    = (r_sel == 1'b0) ? {IWIDTH{1'b0}} : i_tp_s_data[i*IWIDTH+IWIDTH-1:i*IWIDTH];
        end
    endgenerate

    // F/F array
    generate
        for(i = 0; i < 8; i = i + 1) begin : pe_row_loop
            for(j = 0; j < 8; j = j + 1) begin : pe_col_loop
                pe #(
                    .IWIDTH(IWIDTH)
                ) pe_inst (
                    .i_clk  (i_tp_clk),
                    .i_reset(i_tp_reset),
                    .i_sel  (r_sel),
                    .i_row  (w_row[i][j]),
                    .i_col  (w_col[i+1][j]),
                    .o_row  (w_row[i][j+1]),
                    .o_col  (w_col[i][j])
                );
            end
        end
    endgenerate

    // Output Mux
    assign o_tp_m_valid = (cs == S_DONE);
    assign o_tp_m_data  = (r_sel == 1'b0) ? {w_row[0][8], w_row[1][8], w_row[2][8], w_row[3][8], w_row[4][8], w_row[5][8], w_row[6][8], w_row[7][8]} :
                                            {w_col[0][7], w_col[0][6], w_col[0][5], w_col[0][4], w_col[0][3], w_col[0][2], w_col[0][1], w_col[0][0]};
    
endmodule