module dct 
#(
    parameter IWIDTH = 8,
    parameter OWIDTH = 12
)
(
    input                 i_dct_clk,
    input                 i_dct_reset,
    //Slave Interface         
    input                 i_dct_s_valid,
    input  [8*IWIDTH-1:0] i_dct_s_data,
    //Master Interface
    output                o_dct_m_valid,
    output [8*OWIDTH-1:0] o_dct_m_data
);
    localparam S_IDLE = 1'b0;
    localparam S_RUN  = 1'b1;

    reg cs;
    reg ns;

    always@(posedge i_dct_clk) begin
        if(!i_dct_reset)
            cs <= S_IDLE;
        else
            cs <= ns;
    end

    always@(*) begin
        case(cs)
            S_IDLE: ns = (i_dct_s_valid == 1'b1) ? S_RUN  : S_IDLE;
            S_RUN:  ns = (i_dct_s_valid == 1'b0) ? S_IDLE : S_RUN;
        endcase
    end
    
    wire [IWIDTH-1:0] w_x0 = i_dct_s_data[8*IWIDTH-1:7*IWIDTH];
    wire [IWIDTH-1:0] w_x1 = i_dct_s_data[7*IWIDTH-1:6*IWIDTH];
    wire [IWIDTH-1:0] w_x2 = i_dct_s_data[6*IWIDTH-1:5*IWIDTH];
    wire [IWIDTH-1:0] w_x3 = i_dct_s_data[5*IWIDTH-1:4*IWIDTH];
    wire [IWIDTH-1:0] w_x4 = i_dct_s_data[4*IWIDTH-1:3*IWIDTH];
    wire [IWIDTH-1:0] w_x5 = i_dct_s_data[3*IWIDTH-1:2*IWIDTH];
    wire [IWIDTH-1:0] w_x6 = i_dct_s_data[2*IWIDTH-1:IWIDTH];
    wire [IWIDTH-1:0] w_x7 = i_dct_s_data[IWIDTH-1:0];

    // Odd data
    reg signed [IWIDTH+1:0] w_odd_data0;
    reg signed [IWIDTH+1:0] w_odd_data1;
    reg signed [IWIDTH+1:0] w_odd_data2;   
    reg signed [IWIDTH+1:0] w_odd_data3;

    // Even data
    reg signed [IWIDTH+1:0] w_even_data0;
    reg signed [IWIDTH+1:0] w_even_data1;
    reg signed [IWIDTH+1:0] w_even_data2;
    reg signed [IWIDTH+1:0] w_even_data3;

    always@(posedge i_dct_clk) begin
        if(!i_dct_reset) begin
            w_odd_data0  <= {IWIDTH+2{1'b0}};
            w_odd_data1  <= {IWIDTH+2{1'b0}};
            w_odd_data2  <= {IWIDTH+2{1'b0}};
            w_odd_data3  <= {IWIDTH+2{1'b0}};
            w_even_data0 <= {IWIDTH+2{1'b0}};
            w_even_data1 <= {IWIDTH+2{1'b0}};
            w_even_data2 <= {IWIDTH+2{1'b0}};
            w_even_data3 <= {IWIDTH+2{1'b0}};
        end else begin
            w_odd_data0  <= w_x0 - w_x7;
            w_odd_data1  <= w_x1 - w_x6;
            w_odd_data2  <= w_x2 - w_x5;   
            w_odd_data3  <= w_x3 - w_x4;
            w_even_data0 <= w_x0 + w_x7;
            w_even_data1 <= w_x1 + w_x6;
            w_even_data2 <= w_x2 + w_x5;
            w_even_data3 <= w_x3 + w_x4;
        end
    end
    

    // Out data0
    wire signed [IWIDTH+3:0]  w_even_data0_s2     = {w_even_data0, 2'd0};
    wire signed [IWIDTH+4:0]  w_even_sum_data0    = w_even_data0 + w_even_data0_s2;
    wire signed [IWIDTH+9:0]  w_even_sum_data0_s5 = {w_even_sum_data0, 5'd0};
    wire signed [IWIDTH+5:0]  w_even_data0_s4     = {w_even_data0, 4'd0};
    wire signed [IWIDTH+11:0] w_out0_data0        = w_even_sum_data0 + w_even_sum_data0_s5 + w_even_data0_s4; // even0 * d
    
    wire signed [IWIDTH+3:0]  w_even_data1_s2     = {w_even_data1, 2'd0};
    wire signed [IWIDTH+4:0]  w_even_sum_data1    = w_even_data1 + w_even_data1_s2;
    wire signed [IWIDTH+9:0]  w_even_sum_data1_s5 = {w_even_sum_data1, 5'd0};
    wire signed [IWIDTH+5:0]  w_even_data1_s4     = {w_even_data1, 4'd0};
    wire signed [IWIDTH+11:0] w_out0_data1        = w_even_sum_data1 + w_even_sum_data1_s5 + w_even_data1_s4; // even1 * d

    wire signed [IWIDTH+3:0]  w_even_data2_s2     = {w_even_data2, 2'd0};
    wire signed [IWIDTH+4:0]  w_even_sum_data2    = w_even_data2 + w_even_data2_s2;
    wire signed [IWIDTH+9:0]  w_even_sum_data2_s5 = {w_even_sum_data2, 5'd0};
    wire signed [IWIDTH+5:0]  w_even_data2_s4     = {w_even_data2, 4'd0};
    wire signed [IWIDTH+11:0] w_out0_data2        = w_even_sum_data2 + w_even_sum_data2_s5 + w_even_data2_s4; // even2 * d

    wire signed [IWIDTH+3:0]  w_even_data3_s2     = {w_even_data3, 2'd0};
    wire signed [IWIDTH+4:0]  w_even_sum_data3    = w_even_data3 + w_even_data3_s2;
    wire signed [IWIDTH+9:0]  w_even_sum_data3_s5 = {w_even_sum_data3, 5'd0};
    wire signed [IWIDTH+5:0]  w_even_data3_s4     = {w_even_data3, 4'd0};
    wire signed [IWIDTH+11:0] w_out0_data3        = w_even_sum_data3 + w_even_sum_data3_s5 + w_even_data3_s4; // even3 * d

    wire signed [IWIDTH+13:0] w_out0 = w_out0_data0 + w_out0_data1 + w_out0_data2 + w_out0_data3;

    //Out data2
    wire signed [IWIDTH+2:0] w_even_data0_s1 = {w_even_data0, 1'd0};
    // wire signed [IWIDTH+2:0] w_even_data0_s2 = {w_even_data0, 2'd0};
    wire signed [IWIDTH+6:0] w_out2_data0    = w_even_data0 + w_even_data0_s1 + w_even_data0_s2; // even0 * b frac:4
    wire signed [IWIDTH+6:0] w_out2_data1    = w_even_data1_s2;                                  // even1 * f frac:2
    wire signed [IWIDTH+6:0] w_out2_data2    = w_even_data2_s2;                                  // even2 * f (need to be inverted) frac:2
    wire signed [IWIDTH+2:0] w_even_data3_s1 = {w_even_data3, 1'd0};
    // wire signed [IWIDTH+2:0] w_even_data3_s2 = {w_even_data0, 2'd0};
    wire signed [IWIDTH+6:0] w_out2_data3    = w_even_data3 + w_even_data3_s1 + w_even_data3_s2; // even3 * b (need to be inverted)

    wire signed [IWIDTH+8:0] w_out2 = w_out2_data0 + w_out2_data1 - w_out2_data2 - w_out2_data3;

    //Out data4
    wire signed [IWIDTH+11:0] w_out4_data0 = w_out0_data0; // even0 * d
    wire signed [IWIDTH+11:0] w_out4_data1 = w_out0_data1; // even1 * d (need to be inverted)
    wire signed [IWIDTH+11:0] w_out4_data2 = w_out0_data2; // even2 * d (need to be inverted)
    wire signed [IWIDTH+11:0] w_out4_data3 = w_out0_data3; // even3 * d

    wire signed [IWIDTH+13:0] w_out4 = w_out4_data0 - w_out4_data1 - w_out4_data2 + w_out4_data3;

    //Out data6
    wire signed [IWIDTH+6:0] w_out6_data0    = w_even_data0_s2;                                  // even0 * f frac: 2
    wire signed [IWIDTH+2:0] w_even_data1_s1 = {w_even_data1, 1'd0};
    // wire signed [IWIDTH+2:0] w_even_data1_s2 = {w_even_data1, 2'd0};
    wire signed [IWIDTH+6:0] w_out6_data1    = w_even_data1 + w_even_data1_s1 + w_even_data1_s2; // even1 * b (need to be inverted) frac: 4
    wire signed [IWIDTH+2:0] w_even_data2_s1 = {w_even_data2, 1'd0};
    // wire signed [IWIDTH+2:0] w_even_data2_s2 = {w_even_data2, 2'd0};
    wire signed [IWIDTH+6:0] w_out6_data2    = w_even_data2 + w_even_data2_s1 + w_even_data2_s2; // even2 * b frac : 4
    wire signed [IWIDTH+6:0] w_out6_data3    = w_even_data3_s2;                                  // even3 * f (need to be inverted) frac: 2

    wire signed [IWIDTH+8:0] w_out6 = w_out6_data0 - w_out6_data1 + w_out6_data2 - w_out6_data3;

    // Out data1
    wire signed [IWIDTH+3:0] w_odd_data0_s2 = {w_odd_data0, 2'd0};
    wire signed [IWIDTH+5:0] w_out1_data0   = w_odd_data0_s2;               // odd0 * a frac: 1
    wire signed [IWIDTH+2:0] w_odd_data1_s1 = {w_odd_data1, 1'd0};
    wire signed [IWIDTH+5:0] w_out1_data1   = w_odd_data1 + w_odd_data1_s1; // odd1 * c frac: 3
    wire signed [IWIDTH+2:0] w_odd_data2_s1 = {w_odd_data2, 1'd0};
    wire signed [IWIDTH+5:0] w_out1_data2   = w_odd_data2_s1;               // odd2 * e frac: 2
    wire signed [IWIDTH+5:0] w_out1_data3   = w_odd_data3;                  // odd3 * g frac: 3

    wire signed [IWIDTH+7:0] w_out1 = w_out1_data0 + w_out1_data1 + w_out1_data2 + w_out1_data3;

    // Out data3
    wire signed [IWIDTH+2:0] w_odd_data0_s1 = {w_odd_data0, 1'd0};
    wire signed [IWIDTH+5:0] w_out3_data0   = w_odd_data0 + w_odd_data0_s1; // odd0 * c frac: 3
    wire signed [IWIDTH+5:0] w_out3_data1   = w_odd_data1;                  // odd1 * g frac: 3 (need to be inverted)
    wire signed [IWIDTH+3:0] w_odd_data2_s2 = {w_odd_data2, 2'd0};
    wire signed [IWIDTH+5:0] w_out3_data2   = w_odd_data2_s2;               // odd2 * a frac: 1 (need to be inverted)
    wire signed [IWIDTH+2:0] w_odd_data3_s1 = {w_odd_data3, 1'd0};
    wire signed [IWIDTH+5:0] w_out3_data3   = w_odd_data3_s1;               // odd3 * e frac: 2 (need to be inverted)

    wire signed [IWIDTH+7:0] w_out3 = w_out3_data0 - w_out3_data1 - w_out3_data2 - w_out3_data3;

    // Out data5
    // wire signed [IWIDTH+1:0] w_odd_data0_s1   = {w_odd_data0, 1'b0};      
    wire signed [IWIDTH+5:0] w_out5_data0   = w_odd_data0_s1;               // odd0 * e frac: 2
    wire signed [IWIDTH+3:0] w_odd_data1_s2 = {w_odd_data1, 2'd0};
    wire signed [IWIDTH+5:0] w_out5_data1   = w_odd_data1_s2;               // odd1 * a frac: 1 (need to be inverted)
    wire signed [IWIDTH+5:0] w_out5_data2   = w_odd_data2;                  // odd2 * g frac: 3
    // wire signed [IWIDTH+1:0] w_odd_data3_s1 = {w_odd_data3, 1'd0};
    wire signed [IWIDTH+5:0] w_out5_data3   = w_odd_data3 + w_odd_data3_s1; // odd3 * c frac: 3

    wire signed [IWIDTH+7:0] w_out5 = w_out5_data0 - w_out5_data1 + w_out5_data2 + w_out5_data3;
    
    // Out data7
    wire signed [IWIDTH+5:0] w_out7_data0   = w_odd_data0;                  // odd0 * g frac: 3
    wire signed [IWIDTH+5:0] w_out7_data1   = w_odd_data1_s1;               // odd1 * e frac: 2 (need to be inverted)
    // wire signed [IWIDTH:0]   w_odd_data2_s1 = {w_odd_data2, 1'd0};
    wire signed [IWIDTH+5:0] w_out7_data2   = w_odd_data2 + w_odd_data2_s1; // odd2 * c frac: 3 (need to be inverted)
    wire signed [IWIDTH+3:0] w_odd_data3_s2 = {w_odd_data3, 2'd0};
    wire signed [IWIDTH+5:0] w_out7_data3   = w_odd_data3_s2;               // odd3 * a frac: 1 
    wire signed [IWIDTH+7:0] w_out7         = w_out7_data0 - w_out7_data1 + w_out7_data2 - w_out7_data3;
    
    // clamping
    wire signed [IWIDTH-1:0] w_out0_clamp = w_out0[IWIDTH+11:12];   
    wire signed [IWIDTH-1:0] w_out1_clamp = w_out1[IWIDTH+5:6];
    wire signed [IWIDTH-1:0] w_out2_clamp = w_out2[IWIDTH+6:7];
    wire signed [IWIDTH-1:0] w_out3_clamp = w_out3[IWIDTH+5:6];
    wire signed [IWIDTH-1:0] w_out4_clamp = w_out4[IWIDTH+11:12];
    wire signed [IWIDTH-1:0] w_out5_clamp = w_out5[IWIDTH+5:6];
    wire signed [IWIDTH-1:0] w_out6_clamp = w_out6[IWIDTH+6:7];
    wire signed [IWIDTH-1:0] w_out7_clamp = w_out7[IWIDTH+5:6];

    //Zero Paddigng
    wire [OWIDTH-1:0] w_out0_pad = {4'b0, w_out0_clamp};
    wire [OWIDTH-1:0] w_out1_pad = {4'b0, w_out1_clamp};
    wire [OWIDTH-1:0] w_out2_pad = {4'b0, w_out2_clamp};
    wire [OWIDTH-1:0] w_out3_pad = {4'b0, w_out3_clamp};
    wire [OWIDTH-1:0] w_out4_pad = {4'b0, w_out4_clamp};
    wire [OWIDTH-1:0] w_out5_pad = {4'b0, w_out5_clamp};
    wire [OWIDTH-1:0] w_out6_pad = {4'b0, w_out6_clamp};    
    wire [OWIDTH-1:0] w_out7_pad = {4'b0, w_out7_clamp};
    
    assign o_dct_m_data  = {w_out0_pad, w_out1_pad, w_out2_pad, w_out3_pad, w_out4_pad, w_out5_pad, w_out6_pad, w_out7_pad};
    assign o_dct_m_valid = (cs == S_RUN);

endmodule