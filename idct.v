module idct
#(
    parameter IWIDTH = 12,
    parameter OWIDTH = 12
)
(
    input                 i_idct_clk,
    input                 i_idct_reset,
    //Slave Interface         
    input                 i_idct_s_valid,
    input  [8*IWIDTH-1:0] i_idct_s_data,
    //Master Interface
    output                o_idct_m_valid,
    output [8*OWIDTH-1:0] o_idct_m_data
);

    localparam S_IDLE = 1'b0;
    localparam S_RUN  = 1'b1;

    reg cs;
    reg ns;

    always@(posedge i_idct_clk) begin
        if(!i_idct_reset)
            cs <= S_IDLE;
        else
            cs <= ns;
    end

    always@(*) begin
        case(cs)
            S_IDLE: ns = (i_idct_s_valid == 1'b1) ? S_RUN  : S_IDLE;
            S_RUN:  ns = (i_idct_s_valid == 1'b0) ? S_IDLE : S_RUN;
        endcase
    end

    wire [1:0] a = 2'b01;
    wire [4:0] b = 5'b00111;
    wire [3:0] c = 4'b0011;
    wire [9:0] d = 10'b0010110101;
    wire [2:0] e = 3'b001;
    wire [2:0] f = 3'b001;
    wire [3:0] g = 4'b0001; 
    
    reg signed [IWIDTH-1:0] r_x0;
    reg signed [IWIDTH-1:0] r_x1;
    reg signed [IWIDTH-1:0] r_x2;
    reg signed [IWIDTH-1:0] r_x3;
    reg signed [IWIDTH-1:0] r_x4;
    reg signed [IWIDTH-1:0] r_x5;
    reg signed [IWIDTH-1:0] r_x6;
    reg signed [IWIDTH-1:0] r_x7;


    always@(posedge i_idct_clk) begin
        if(!i_idct_reset) begin
            r_x0 <= {IWIDTH{1'b0}};
            r_x1 <= {IWIDTH{1'b0}};
            r_x2 <= {IWIDTH{1'b0}};
            r_x3 <= {IWIDTH{1'b0}};
            r_x4 <= {IWIDTH{1'b0}};
            r_x5 <= {IWIDTH{1'b0}};
            r_x6 <= {IWIDTH{1'b0}};
            r_x7 <= {IWIDTH{1'b0}};
        end else begin
            r_x0 <= i_idct_s_data[8*IWIDTH-1:7*IWIDTH];
            r_x1 <= i_idct_s_data[7*IWIDTH-1:6*IWIDTH];
            r_x2 <= i_idct_s_data[6*IWIDTH-1:5*IWIDTH];   
            r_x3 <= i_idct_s_data[5*IWIDTH-1:4*IWIDTH];
            r_x4 <= i_idct_s_data[4*IWIDTH-1:3*IWIDTH];
            r_x5 <= i_idct_s_data[3*IWIDTH-1:2*IWIDTH];
            r_x6 <= i_idct_s_data[2*IWIDTH-1:IWIDTH];
            r_x7 <= i_idct_s_data[IWIDTH-1:0];
        end
    end
    
    //Out0
    wire signed [IWIDTH+1:0] w_x0_s2         = {r_x0 , 2'b0};
    wire signed [IWIDTH+2:0] w_sum_x0        = r_x0 + w_x0_s2;
    wire signed [IWIDTH+3:0] w_x0_s4         = {r_x0, 4'b0};
    wire signed [IWIDTH+7:0] w_sum_x0_s5     = {w_sum_x0, 5'b0};
    wire signed [IWIDTH+7:0] w_out0_data0    = w_sum_x0 + w_x0_s4 + w_sum_x0_s5;     // x0 * d frac:9
    wire signed [IWIDTH-1:0] w_out0_data1    = r_x1;                                 // x1 * a frac:1
    wire signed [IWIDTH+7:0] w_out0_data1_s8 = {w_out0_data1, 8'b0};                 // x1 * a frac:9
    wire signed [IWIDTH:0]   w_x2_s1         = {r_x2, 1'b0};
    wire signed [IWIDTH+1:0] w_x2_s2         = {r_x2, 2'b0};
    wire signed [IWIDTH+3:0] w_out0_data2    = r_x2 + w_x2_s1 + w_x2_s2;             // x2 * b frac:4
    wire signed [IWIDTH+7:0] w_out0_data2_s5 = {w_out0_data2, 5'b0};                 // x2 * b frac:9
    wire signed [IWIDTH:0]   w_x3_s1         = {r_x3, 1'b0};
    wire signed [IWIDTH+1:0] w_out0_data3    = w_x3_s1 + r_x3;                       // x3 * c frac:3
    wire signed [IWIDTH+7:0] w_out0_data3_s6 = {w_out0_data3, 6'b0};                 // x3 * c frac:9
    wire signed [IWIDTH+1:0] w_x4_s2         = {r_x4 , 2'b0};
    wire signed [IWIDTH+2:0] w_sum_x4        = r_x4 + w_x4_s2;
    wire signed [IWIDTH+3:0] w_x4_s4         = {r_x4, 4'b0};
    wire signed [IWIDTH+7:0] w_sum_x4_s5     = {w_sum_x4, 5'b0};
    wire signed [IWIDTH+7:0] w_out0_data4    = w_sum_x4 + w_x4_s4 + w_sum_x4_s5;     // x4 * d frac:9
    wire signed [IWIDTH-1:0] w_out0_data5    = r_x5;                                 // X5 * e frac:2 
    wire signed [IWIDTH+6:0] w_out0_data5_s7 = {w_out0_data5, 7'b0};                 // x5 * e frac:9
    wire signed [IWIDTH-1:0] w_out0_data6    = r_x6;                                 // x6 * f frac:2
    wire signed [IWIDTH+6:0] w_out0_data6_s7 = {w_out0_data6, 7'b0};                 // x6 * f frac:9
    wire signed [IWIDTH-1:0] w_out0_data7    = r_x7;                                 // x7 * g frac:3
    wire signed [IWIDTH+5:0] w_out0_data7_s6 = {w_out0_data7, 6'b0};                 // x7 * g frac:9

    wire signed [IWIDTH+7:0] w_out0 = w_out0_data0 + w_out0_data1_s8 + w_out0_data2_s5 + w_out0_data3_s6 + w_out0_data4 + w_out0_data5_s7 + w_out0_data6_s7 + w_out0_data7_s6;

    //Out1
    wire signed [IWIDTH+7:0] w_out1_data0    = w_out0_data0;                         // x0 * d frac:9
    wire signed [IWIDTH:0]   w_x1_s1         = {r_x1, 1'b0};
    wire signed [IWIDTH+1:0] w_out1_data1    = w_x1_s1 + r_x1;                       // x1 * c frac:3
    wire signed [IWIDTH+7:0] w_out1_data1_s6 = {w_out1_data1, 6'b0};                 // x1 * c frac:9
    wire signed [IWIDTH-1:0] w_out1_data2    = r_x2;                                 // x2 * f frac:2
    wire signed [IWIDTH+6:0] w_out1_data2_s7 = {w_out1_data2, 7'b0};                 // x2 * f frac:9
    wire signed [IWIDTH-1:0] w_out1_data3    = r_x3;                                 // x3 * g frac:3
    wire signed [IWIDTH+5:0] w_out1_data3_s6 = {w_out1_data3, 6'b0};                 // x3 * g frac:9 (need to be inverted)
    wire signed [IWIDTH+7:0] w_out1_data4    = w_out0_data4;                         // x4 * d frac:9 (need to be inverted)
    wire signed [IWIDTH-1:0] w_out1_data5    = r_x5;                                 // x5 * a frac:1 
    wire signed [IWIDTH+7:0] w_out1_data5_s8 = {w_out1_data5, 8'b0};                 // x5 * a frac:9 (need to be inverted)
    wire signed [IWIDTH:0]   w_x6_s1         = {r_x6, 1'b0};
    wire signed [IWIDTH+1:0] w_x6_s2         = {r_x6, 2'b0};
    wire signed [IWIDTH+3:0] w_out1_data6    = w_x6_s2 + w_x6_s1 + r_x6;             // x6 * b frac:4
    wire signed [IWIDTH+7:0] w_out1_data6_s6 = {w_out1_data6, 5'b0};                 // x6 * b frac:9 (need to be inverted)
    wire signed [IWIDTH-1:0] w_out1_data7    = r_x7;                                 // x7 * e frac:2 
    wire signed [IWIDTH+6:0] w_out1_data7_s7 = {w_out1_data7, 7'b0};                 // x7 * e frac:9 (need to be inverted)

    wire signed [IWIDTH+7:0] w_out1 = w_out1_data0 + w_out1_data1_s6 + w_out1_data2_s7 - w_out1_data3_s6 - w_out1_data4 - w_out1_data5_s8 - w_out1_data6_s6 - w_out1_data7_s7;

    //Out2
    wire signed [IWIDTH+7:0] w_out2_data0    = w_out0_data0;                         // x0 * d frac:9
    wire signed [IWIDTH-1:0] w_out2_data1    = r_x1;                                 // x1 * e frac:2
    wire signed [IWIDTH+6:0] w_out2_data1_s7 = {w_out2_data1, 7'b0};                 // x1 * e frac:9
    wire signed [IWIDTH+6:0] w_out2_data2_s7 = w_out1_data2_s7;                      // x2 * f frac:9 (need to be inverted)
    wire signed [IWIDTH-1:0] w_out2_data3   = r_x3;                                  // x3 * a frac:1
    wire signed [IWIDTH+7:0] w_out2_data3_s8 = {w_out2_data3, 8'b0};                 // x3 * a frac:9 (need to be inverted)
    wire signed [IWIDTH+7:0] w_out2_data4    = w_out0_data4;                         // x4 * d frac:9
    wire signed [IWIDTH+1:0] w_out2_data5    = r_x5;                                 // x5 * g frac:3
    wire signed [IWIDTH+7:0] w_out2_data5_s6 = {w_out2_data5, 6'b0};                 // x5 * g frac:9
    wire signed [IWIDTH+6:0] w_out2_data6_s6 = w_out1_data6_s6;                      // x6 * b frac:9 (need to be inverted)
    wire signed [IWIDTH:0]   w_x7_s1         = {r_x7, 1'b0};
    wire signed [IWIDTH+1:0] w_out2_data7    = w_x7_s1 + r_x7;                       // x7 * c frac:3
    wire signed [IWIDTH+7:0] w_out2_data7_s6 = {w_out2_data7, 6'b0};                 // x7 * c frac:9 (need to be inverted)

    wire signed [IWIDTH+7:0] w_out2 = w_out2_data0 + w_out2_data1_s7 - w_out2_data2_s7 - w_out2_data3_s8 - w_out2_data4 + w_out2_data5_s6 + w_out2_data6_s6 + w_out2_data7_s6;

    //Out3
    wire signed [IWIDTH+7:0] w_out3_data0    = w_out0_data0;                         // x0 * d frac:9
    wire signed [IWIDTH-1:0] w_out3_data1    = r_x1;                                 // x1 * g frac:3
    wire signed [IWIDTH+5:0] w_out3_data1_s6 = {w_out3_data1, 6'b0};                 // x1 * g frac:9 
    wire signed [IWIDTH+7:0] w_out3_data2_s5 = w_out0_data2_s5;                      // x2 * b frac:9 (need to be inverted)
    wire signed [IWIDTH-1:0] w_out3_data3    = r_x3;                                 // x3 * e frac:2
    wire signed [IWIDTH+6:0] w_out3_data3_s7 = {w_out3_data3, 7'b0};                 // x3 * e frac:9 (need to be inverted)
    wire signed [IWIDTH+7:0] w_out3_data4    = w_out0_data4;                         // x4 * d frac:9
    wire signed [IWIDTH:0]   w_x5_s1         = {r_x5, 1'b0};
    wire signed [IWIDTH+1:0] w_out3_data5    = w_x5_s1 + r_x5;                       // x5 * c frac:3
    wire signed [IWIDTH+7:0] w_out3_data5_s6 = {w_out3_data5, 6'b0};                 // x5 * c frac:9
    wire signed [IWIDTH+6:0] w_out3_data6_s7 = w_out0_data6_s7;                      // x6 * f frac:9 (need to be inverted)
    wire signed [IWIDTH-1:0] w_out3_data7    = r_x7;                                 // x7 * a frac:1 
    wire signed [IWIDTH+7:0] w_out3_data7_s8 = {w_out3_data7, 8'b0};                 // x7 * a frac:9 (need to be inverted)

    wire signed [IWIDTH+7:0] w_out3 = w_out3_data0 + w_out3_data1_s6 - w_out3_data2_s5 - w_out3_data3_s7 + w_out3_data4 + w_out3_data5_s6 - w_out3_data6_s7 - w_out3_data7_s8;

    //Out4
    wire signed [IWIDTH+7:0] w_out4_data0    = w_out0_data0;                         // x0 * d frac:9
    wire signed [IWIDTH+5:0] w_out4_data1_s6 = w_out3_data1_s6;                      // x1 * g frac:9 (need to be inverted)
    wire signed [IWIDTH+7:0] w_out4_data2_s5 = w_out0_data2_s5;                      // x2 * b frac:9 (need to be inverted)
    wire signed [IWIDTH+6:0] w_out4_data3_s7 = w_out3_data3_s7;                      // x3 * e frac:9  
    wire signed [IWIDTH+7:0] w_out4_data4    = w_out0_data4;                         // x0 * d frac:9
    wire signed [IWIDTH+7:0] w_out4_data5_s6 = w_out3_data5_s6;                      // x5 * c frac:9 (need to be inverted)
    wire signed [IWIDTH+6:0] w_out4_data6_s7 = w_out0_data6_s7;                      // x6 * f frac:9 (need to be inverted)
    wire signed [IWIDTH+7:0] w_out4_data7_s8 = w_out3_data7_s8;                      // x7 * a frac:9 

    wire signed [IWIDTH+7:0] w_out4 = w_out4_data0 - w_out4_data1_s6 - w_out4_data2_s5 + w_out4_data3_s7 + w_out4_data4 - w_out4_data5_s6 - w_out4_data6_s7 + w_out4_data7_s8;

    //Out5
    wire signed [IWIDTH+7:0] w_out5_data0    = w_out0_data0;                         // x0 * d frac:9
    wire signed [IWIDTH+6:0] w_out5_data1_s7 = w_out2_data1_s7;                      // x1 * e frac:9 (need to be inverted)
    wire signed [IWIDTH+6:0] w_out5_data2_s7 = w_out1_data2_s7;                      // x2 * f frac:9 (need to be inverted)
    wire signed [IWIDTH+7:0] w_out5_data3_s8 = w_out2_data3_s8;                      // x3 * a frac:9
    wire signed [IWIDTH+7:0] w_out5_data4    = w_out0_data4;                         // x4 * d frac:9 (need to be inverted)
    wire signed [IWIDTH+7:0] w_out5_data5_s6 = w_out2_data5_s6;                      // x5 * g frac:9 (need to be inverted)
    wire signed [IWIDTH+6:0] w_out5_data6_s6 = w_out1_data6_s6;                      // x6 * b frac:9 
    wire signed [IWIDTH+7:0] w_out5_data7_s6 = w_out2_data7_s6;                      // x7 * c frac:9 (need to be inverted)

    wire signed [IWIDTH+7:0] w_out5 = w_out5_data0 - w_out5_data1_s7 - w_out5_data2_s7 + w_out5_data3_s8 - w_out5_data4 - w_out5_data5_s6 + w_out5_data6_s6 - w_out5_data7_s6;

    //Out6
    wire signed [IWIDTH+7:0] w_out6_data0    = w_out0_data0;                         // x0 * d frac:9
    wire signed [IWIDTH+7:0] w_out6_data1_s6 = w_out1_data1_s6;                      // x1 * c frac:9 (need to be inverted)
    wire signed [IWIDTH+6:0] w_out6_data2_s7 = w_out1_data2_s7;                      // x2 * f frac:9 
    wire signed [IWIDTH+5:0] w_out6_data3_s6 = w_out1_data3_s6;                      // x3 * g frac:9
    wire signed [IWIDTH+7:0] w_out6_data4    = w_out0_data4;                         // x4 * d frac:9 (need to be inverted)
    wire signed [IWIDTH+7:0] w_out6_data5_s8 = {w_out1_data5, 8'b0};                 // x5 * a frac:9 
    wire signed [IWIDTH+6:0] w_out6_data6_s6 = w_out1_data6_s6;                      // x6 * b frac:9 (need to be inverted)
    wire signed [IWIDTH+6:0] w_out6_data7_s7 = w_out1_data7_s7;                      // x7 * e frac:9

    wire signed [IWIDTH+7:0] w_out6 = w_out6_data0 - w_out6_data1_s6 + w_out6_data2_s7 + w_out6_data3_s6 - w_out6_data4 + w_out6_data5_s8 - w_out6_data6_s6 + w_out6_data7_s7;

    //Out7
    wire signed [IWIDTH+7:0] w_out7_data0    = w_out0_data0;                         // x0 * d frac:9
    wire signed [IWIDTH+7:0] w_out7_data1_s8 = w_out0_data1_s8;                      // x1 * a frac:9 (need to be inverted)
    wire signed [IWIDTH+7:0] w_out7_data2_s5 = w_out0_data2_s5;                      // x2 * b frac:9 
    wire signed [IWIDTH+7:0] w_out7_data3_s6 = w_out0_data3_s6;                      // x3 * c frac:9 (need to be inverted)
    wire signed [IWIDTH+7:0] w_out7_data4    = w_out0_data4;                         // x4 * d frac:9 
    wire signed [IWIDTH+6:0] w_out7_data5_s7 = w_out0_data5_s7;                      // x5 * e frac:9 (need to be inverted)
    wire signed [IWIDTH+6:0] w_out7_data6_s7 = w_out0_data6_s7;                      // x6 * f frac:9 
    wire signed [IWIDTH+5:0] w_out7_data7_s6 = w_out0_data7_s6;                      // x7 * g frac:9 (need to be inverted)

    wire signed [IWIDTH+7:0] w_out7 = w_out7_data0 - w_out7_data1_s8 + w_out7_data2_s5 - w_out7_data3_s6 + w_out7_data4 - w_out7_data5_s7 + w_out7_data6_s7 - w_out7_data7_s6; 

    // clamping
    wire signed [OWIDTH-1:0] w_out0_clamp = w_out0[OWIDTH+7:8];   
    wire signed [OWIDTH-1:0] w_out1_clamp = w_out1[OWIDTH+7:8];
    wire signed [OWIDTH-1:0] w_out2_clamp = w_out2[OWIDTH+7:8];
    wire signed [OWIDTH-1:0] w_out3_clamp = w_out3[OWIDTH+7:8];
    wire signed [OWIDTH-1:0] w_out4_clamp = w_out4[OWIDTH+7:8];
    wire signed [OWIDTH-1:0] w_out5_clamp = w_out5[OWIDTH+7:8];
    wire signed [OWIDTH-1:0] w_out6_clamp = w_out6[OWIDTH+7:8];
    wire signed [OWIDTH-1:0] w_out7_clamp = w_out7[OWIDTH+7:8];

    assign o_idct_m_data  = {w_out0_clamp, w_out1_clamp, w_out2_clamp, w_out3_clamp, w_out4_clamp, w_out5_clamp, w_out6_clamp, w_out7_clamp};
    assign o_idct_m_valid = (cs == S_RUN);

endmodule