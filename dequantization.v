module dequantization
#(
    parameter IWIDTH = 8,
    parameter OWIDTH = 12
)
(
    input                 i_dequant_clk,
    input                 i_dequant_reset,
    input                 i_dequant_s_valid,
    input  [8*IWIDTH-1:0] i_dequant_s_data,
    output                o_dequant_m_valid,
    output [8*OWIDTH-1:0] o_dequant_m_data 
);
    localparam row0 = 3'b000;
    localparam row1 = 3'b001;
    localparam row2 = 3'b010;
    localparam row3 = 3'b011;
    localparam row4 = 3'b100;
    localparam row5 = 3'b101;
    localparam row6 = 3'b110;
    localparam row7 = 3'b111; 

    localparam M8   = 3;
    localparam M16  = 4;
    localparam M32  = 5;
    localparam M64  = 6;
    localparam M128 = 7;

    reg [2:0] r_sel;

    // Select Counter
    always@(posedge i_dequant_clk) begin
        if(!i_dequant_reset)
            r_sel <= 3'b0;
        else if(i_dequant_s_valid)
            r_sel <= r_sel + 1'b1;
        else
            r_sel <= r_sel;
    end

    reg  signed [OWIDTH-1:0] w_dequant_x0;
    reg  signed [OWIDTH-1:0] w_dequant_x1;
    reg  signed [OWIDTH-1:0] w_dequant_x2;
    reg  signed [OWIDTH-1:0] w_dequant_x3;
    reg  signed [OWIDTH-1:0] w_dequant_x4;
    reg  signed [OWIDTH-1:0] w_dequant_x5;
    reg  signed [OWIDTH-1:0] w_dequant_x6;
    reg  signed [OWIDTH-1:0] w_dequant_x7;

    // Input Split
    wire signed [IWIDTH-1:0] w_x0 = i_dequant_s_data[8*IWIDTH-1:7*IWIDTH];
    wire signed [IWIDTH-1:0] w_x1 = i_dequant_s_data[7*IWIDTH-1:6*IWIDTH];
    wire signed [IWIDTH-1:0] w_x2 = i_dequant_s_data[6*IWIDTH-1:5*IWIDTH];
    wire signed [IWIDTH-1:0] w_x3 = i_dequant_s_data[5*IWIDTH-1:4*IWIDTH];
    wire signed [IWIDTH-1:0] w_x4 = i_dequant_s_data[4*IWIDTH-1:3*IWIDTH];
    wire signed [IWIDTH-1:0] w_x5 = i_dequant_s_data[3*IWIDTH-1:2*IWIDTH];
    wire signed [IWIDTH-1:0] w_x6 = i_dequant_s_data[2*IWIDTH-1:IWIDTH];
    wire signed [IWIDTH-1:0] w_x7 = i_dequant_s_data[IWIDTH-1:0];



    // Multiplication
    // row0
    wire signed [IWIDTH-1+M16:0] w_row0_x0 = {w_x0, {M16{1'b0}}};
    wire signed [IWIDTH-1+M8:0]  w_row0_x1 = {w_x1, {M8{1'b0}}};
    wire signed [IWIDTH-1+M8:0]  w_row0_x2 = {w_x2, {M8{1'b0}}};
    wire signed [IWIDTH-1+M8:0]  w_row0_x3 = {w_x3, {M8{1'b0}}};
    wire signed [IWIDTH-1+M16:0] w_row0_x4 = {w_x4, {M16{1'b0}}};
    wire signed [IWIDTH-1+M16:0] w_row0_x5 = {w_x5, {M16{1'b0}}};
    wire signed [IWIDTH-1+M32:0] w_row0_x6 = {w_x6, {M32{1'b0}}};
    wire signed [IWIDTH-1+M32:0] w_row0_x7 = {w_x7, {M32{1'b0}}};

    wire signed [OWIDTH-1:0] w_row0_x0_clamp = {w_row0_x0[IWIDTH-1+M16], w_row0_x0[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row0_x1_clamp = {w_row0_x1[IWIDTH-1+M8],  w_row0_x1[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row0_x2_clamp = {w_row0_x2[IWIDTH-1+M8],  w_row0_x2[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row0_x3_clamp = {w_row0_x3[IWIDTH-1+M8], w_row0_x3[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row0_x4_clamp = {w_row0_x4[IWIDTH-1+M16], w_row0_x4[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row0_x5_clamp = {w_row0_x5[IWIDTH-1+M16], w_row0_x5[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row0_x6_clamp = {w_row0_x6[IWIDTH-1+M32], w_row0_x6[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row0_x7_clamp = {w_row0_x7[IWIDTH-1+M32], w_row0_x7[OWIDTH-2:0]};

    // row1
    wire signed [IWIDTH-1+M8:0]   w_row1_x0 = {w_x0, {M8{1'b0}}}; 
    wire signed [IWIDTH-1+M8:0]   w_row1_x1 = {w_x1, {M8{1'b0}}};
    wire signed [IWIDTH-1+M8:0]   w_row1_x2 = {w_x2, {M8{1'b0}}};
    wire signed [IWIDTH-1+M16:0]  w_row1_x3 = {w_x3, {M16{1'b0}}};
    wire signed [IWIDTH-1+M16:0]  w_row1_x4 = {w_x4, {M16{1'b0}}};
    wire signed [IWIDTH-1+M32:0]  w_row1_x5 = {w_x5, {M32{1'b0}}};
    wire signed [IWIDTH-1+M64:0]  w_row1_x6 = {w_x6, {M64{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row1_x7 = {w_x7, {M128{1'b0}}};

    wire signed [OWIDTH-1:0] w_row1_x0_clamp = {w_row1_x0[IWIDTH-1+M8],  w_row1_x0[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row1_x1_clamp = {w_row1_x1[IWIDTH-1+M8],  w_row1_x1[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row1_x2_clamp = {w_row1_x2[IWIDTH-1+M8],  w_row1_x2[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row1_x3_clamp = {w_row1_x3[IWIDTH-1+M16], w_row1_x3[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row1_x4_clamp = {w_row1_x4[IWIDTH-1+M16], w_row1_x4[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row1_x5_clamp = {w_row1_x5[IWIDTH-1+M32], w_row1_x5[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row1_x6_clamp = {w_row1_x6[IWIDTH-1+M64], w_row1_x6[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row1_x7_clamp = {w_row1_x7[IWIDTH-1+M128], w_row1_x7[OWIDTH-2:0]};

    // row2 (8   8   16  16  32   32   64   32)
    wire signed [IWIDTH-1+M8:0]  w_row2_x0 = {w_x0, {M8{1'b0}}}; 
    wire signed [IWIDTH-1+M8:0]  w_row2_x1 = {w_x1, {M8{1'b0}}};
    wire signed [IWIDTH-1+M16:0] w_row2_x2 = {w_x2, {M16{1'b0}}};
    wire signed [IWIDTH-1+M16:0] w_row2_x3 = {w_x3, {M16{1'b0}}};
    wire signed [IWIDTH-1+M32:0] w_row2_x4 = {w_x4, {M32{1'b0}}};
    wire signed [IWIDTH-1+M32:0] w_row2_x5 = {w_x5, {M32{1'b0}}};
    wire signed [IWIDTH-1+M64:0] w_row2_x6 = {w_x6, {M64{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row2_x7 = {w_x7, {M128{1'b0}}};

    wire signed [OWIDTH-1:0] w_row2_x0_clamp = {w_row2_x0[IWIDTH-1+M8],  w_row2_x0[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row2_x1_clamp = {w_row2_x1[IWIDTH-1+M8],  w_row2_x1[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row2_x2_clamp = {w_row2_x2[IWIDTH-1+M16], w_row2_x2[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row2_x3_clamp = {w_row2_x3[IWIDTH-1+M16], w_row2_x3[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row2_x4_clamp = {w_row2_x4[IWIDTH-1+M32], w_row2_x4[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row2_x5_clamp = {w_row2_x5[IWIDTH-1+M32], w_row2_x5[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row2_x6_clamp = {w_row2_x6[IWIDTH-1+M64], w_row2_x6[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row2_x7_clamp = {w_row2_x7[IWIDTH-1+M128], w_row2_x7[OWIDTH-2:0]};

    // row3 (8   16  16  16  32   64   64   32)
    wire signed [IWIDTH-1+M16:0]  w_row3_x0 = {w_x0, {M16{1'b0}}}; 
    wire signed [IWIDTH-1+M16:0]  w_row3_x1 = {w_x1, {M16{1'b0}}};
    wire signed [IWIDTH-1+M16:0]  w_row3_x2 = {w_x2, {M16{1'b0}}};
    wire signed [IWIDTH-1+M16:0]  w_row3_x3 = {w_x3, {M16{1'b0}}};
    wire signed [IWIDTH-1+M32:0]  w_row3_x4 = {w_x4, {M32{1'b0}}};
    wire signed [IWIDTH-1+M64:0]  w_row3_x5 = {w_x5, {M64{1'b0}}};
    wire signed [IWIDTH-1+M64:0]  w_row3_x6 = {w_x6, {M64{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row3_x7 = {w_x7, {M128{1'b0}}};

    wire signed [OWIDTH-1:0] w_row3_x0_clamp = {w_row3_x0[IWIDTH-1+M16],  w_row3_x0[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row3_x1_clamp = {w_row3_x1[IWIDTH-1+M16], w_row3_x1[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row3_x2_clamp = {w_row3_x2[IWIDTH-1+M16], w_row3_x2[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row3_x3_clamp = {w_row3_x3[IWIDTH-1+M16], w_row3_x3[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row3_x4_clamp = {w_row3_x4[IWIDTH-1+M32], w_row3_x4[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row3_x5_clamp = {w_row3_x5[IWIDTH-1+M64], w_row3_x5[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row3_x6_clamp = {w_row3_x6[IWIDTH-1+M64], w_row3_x6[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row3_x7_clamp = {w_row3_x7[IWIDTH-1+M128], w_row3_x7[OWIDTH-2:0]};

    // row4 (16  16  32  32  64   128  128  64)
    wire signed [IWIDTH-1+M16:0]  w_row4_x0 = {w_x0, {M16{1'b0}}}; 
    wire signed [IWIDTH-1+M16:0]  w_row4_x1 = {w_x1, {M16{1'b0}}};
    wire signed [IWIDTH-1+M32:0]  w_row4_x2 = {w_x2, {M32{1'b0}}};
    wire signed [IWIDTH-1+M32:0]  w_row4_x3 = {w_x3, {M32{1'b0}}};
    wire signed [IWIDTH-1+M64:0]  w_row4_x4 = {w_x4, {M64{1'b0}}};
    wire signed [IWIDTH-1+M64:0]  w_row4_x5 = {w_x5, {M64{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row4_x6 = {w_x6, {M128{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row4_x7 = {w_x7, {M128{1'b0}}};

    wire signed [OWIDTH-1:0] w_row4_x0_clamp = {w_row4_x0[IWIDTH-1+M16],  w_row4_x0[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row4_x1_clamp = {w_row4_x1[IWIDTH-1+M16],  w_row4_x1[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row4_x2_clamp = {w_row4_x2[IWIDTH-1+M32],  w_row4_x2[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row4_x3_clamp = {w_row4_x3[IWIDTH-1+M32],  w_row4_x3[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row4_x4_clamp = {w_row4_x4[IWIDTH-1+M64],  w_row4_x4[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row4_x5_clamp = {w_row4_x5[IWIDTH-1+M64],  w_row4_x5[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row4_x6_clamp = {w_row4_x6[IWIDTH-1+M128], w_row4_x6[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row4_x7_clamp = {w_row4_x7[IWIDTH-1+M128], w_row4_x7[OWIDTH-2:0]};

    // row5 (16  32  32  64  64   128  128  128)
    wire signed [IWIDTH-1+M32:0]  w_row5_x0 = {w_x0, {M32{1'b0}}}; 
    wire signed [IWIDTH-1+M32:0]  w_row5_x1 = {w_x1, {M32{1'b0}}};
    wire signed [IWIDTH-1+M32:0]  w_row5_x2 = {w_x2, {M32{1'b0}}};
    wire signed [IWIDTH-1+M64:0]  w_row5_x3 = {w_x3, {M64{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row5_x4 = {w_x4, {M128{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row5_x5 = {w_x5, {M128{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row5_x6 = {w_x6, {M128{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row5_x7 = {w_x7, {M128{1'b0}}};

    wire signed [OWIDTH-1:0] w_row5_x0_clamp = {w_row5_x0[IWIDTH-1+M32],  w_row5_x0[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row5_x1_clamp = {w_row5_x1[IWIDTH-1+M32],  w_row5_x1[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row5_x2_clamp = {w_row5_x2[IWIDTH-1+M32],  w_row5_x2[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row5_x3_clamp = {w_row5_x3[IWIDTH-1+M64],  w_row5_x3[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row5_x4_clamp = {w_row5_x4[IWIDTH-1+M128], w_row5_x4[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row5_x5_clamp = {w_row5_x5[IWIDTH-1+M128], w_row5_x5[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row5_x6_clamp = {w_row5_x6[IWIDTH-1+M128], w_row5_x6[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row5_x7_clamp = {w_row5_x7[IWIDTH-1+M128], w_row5_x7[OWIDTH-2:0]};

    // row6 (32  64  64  64  128  128  128  128)
    wire signed [IWIDTH-1+M32:0]  w_row6_x0 = {w_x0, {M32{1'b0}}}; 
    wire signed [IWIDTH-1+M32:0]  w_row6_x1 = {w_x1, {M32{1'b0}}};
    wire signed [IWIDTH-1+M64:0]  w_row6_x2 = {w_x2, {M64{1'b0}}};
    wire signed [IWIDTH-1+M64:0]  w_row6_x3 = {w_x3, {M64{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row6_x4 = {w_x4, {M128{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row6_x5 = {w_x5, {M128{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row6_x6 = {w_x6, {M128{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row6_x7 = {w_x7, {M128{1'b0}}};

    wire signed [OWIDTH-1:0] w_row6_x0_clamp = {w_row6_x0[IWIDTH-1+M32],  w_row6_x0[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row6_x1_clamp = {w_row6_x1[IWIDTH-1+M32],  w_row6_x1[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row6_x2_clamp = {w_row6_x2[IWIDTH-1+M64],  w_row6_x2[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row6_x3_clamp = {w_row6_x3[IWIDTH-1+M64],  w_row6_x3[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row6_x4_clamp = {w_row6_x4[IWIDTH-1+M128], w_row6_x4[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row6_x5_clamp = {w_row6_x5[IWIDTH-1+M128], w_row6_x5[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row6_x6_clamp = {w_row6_x6[IWIDTH-1+M128], w_row6_x6[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row6_x7_clamp = {w_row6_x7[IWIDTH-1+M128], w_row6_x7[OWIDTH-2:0]};

    // row7 
    wire signed [IWIDTH-1+M32:0]  w_row7_x0 = {w_x0, {M32{1'b0}}}; 
    wire signed [IWIDTH-1+M32:0]  w_row7_x1 = {w_x1, {M32{1'b0}}};
    wire signed [IWIDTH-1+M32:0]  w_row7_x2 = {w_x2, {M32{1'b0}}};
    wire signed [IWIDTH-1+M32:0]  w_row7_x3 = {w_x3, {M32{1'b0}}};
    wire signed [IWIDTH-1+M64:0]  w_row7_x4 = {w_x4, {M64{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row7_x5 = {w_x5, {M128{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row7_x6 = {w_x6, {M128{1'b0}}};
    wire signed [IWIDTH-1+M128:0] w_row7_x7 = {w_x7, {M128{1'b0}}};

    wire signed [OWIDTH-1:0] w_row7_x0_clamp = {w_row7_x0[IWIDTH-1+M32],  w_row7_x0[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row7_x1_clamp = {w_row7_x1[IWIDTH-1+M32], w_row7_x1[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row7_x2_clamp = {w_row7_x2[IWIDTH-1+M32], w_row7_x2[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row7_x3_clamp = {w_row7_x3[IWIDTH-1+M32], w_row7_x3[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row7_x4_clamp = {w_row7_x4[IWIDTH-1+M64], w_row7_x4[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row7_x5_clamp = {w_row7_x5[IWIDTH-1+M128], w_row7_x5[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row7_x6_clamp = {w_row7_x6[IWIDTH-1+M128], w_row7_x6[OWIDTH-2:0]};
    wire signed [OWIDTH-1:0] w_row7_x7_clamp = {w_row7_x7[IWIDTH-1+M128], w_row7_x7[OWIDTH-2:0]};

    // Quantization mux
    always@(*)begin
        case(r_sel)
            row0: begin
                w_dequant_x0 = w_row0_x0_clamp;
                w_dequant_x1 = w_row0_x1_clamp;
                w_dequant_x2 = w_row0_x2_clamp;
                w_dequant_x3 = w_row0_x3_clamp;
                w_dequant_x4 = w_row0_x4_clamp;
                w_dequant_x5 = w_row0_x5_clamp;
                w_dequant_x6 = w_row0_x6_clamp;
                w_dequant_x7 = w_row0_x7_clamp;
            end
            row1: begin
                w_dequant_x0 = w_row1_x0_clamp;
                w_dequant_x1 = w_row1_x1_clamp;
                w_dequant_x2 = w_row1_x2_clamp;
                w_dequant_x3 = w_row1_x3_clamp;
                w_dequant_x4 = w_row1_x4_clamp;
                w_dequant_x5 = w_row1_x5_clamp;
                w_dequant_x6 = w_row1_x6_clamp;
                w_dequant_x7 = w_row1_x7_clamp;
            end
            row2: begin
                w_dequant_x0 = w_row2_x0_clamp;
                w_dequant_x1 = w_row2_x1_clamp;
                w_dequant_x2 = w_row2_x2_clamp;
                w_dequant_x3 = w_row2_x3_clamp;
                w_dequant_x4 = w_row2_x4_clamp;
                w_dequant_x5 = w_row2_x5_clamp;
                w_dequant_x6 = w_row2_x6_clamp;
                w_dequant_x7 = w_row2_x7_clamp;
            end
            row3: begin
                w_dequant_x0 = w_row3_x0_clamp;
                w_dequant_x1 = w_row3_x1_clamp;
                w_dequant_x2 = w_row3_x2_clamp;
                w_dequant_x3 = w_row3_x3_clamp;
                w_dequant_x4 = w_row3_x4_clamp;
                w_dequant_x5 = w_row3_x5_clamp;
                w_dequant_x6 = w_row3_x6_clamp;
                w_dequant_x7 = w_row3_x7_clamp;
            end
            row4: begin
                w_dequant_x0 = w_row4_x0_clamp;
                w_dequant_x1 = w_row4_x1_clamp;
                w_dequant_x2 = w_row4_x2_clamp;
                w_dequant_x3 = w_row4_x3_clamp;
                w_dequant_x4 = w_row4_x4_clamp;
                w_dequant_x5 = w_row4_x5_clamp;
                w_dequant_x6 = w_row4_x6_clamp;
                w_dequant_x7 = w_row4_x7_clamp;
            end
            row5: begin
                w_dequant_x0 = w_row5_x0_clamp;
                w_dequant_x1 = w_row5_x1_clamp;
                w_dequant_x2 = w_row5_x2_clamp;
                w_dequant_x3 = w_row5_x3_clamp;
                w_dequant_x4 = w_row5_x4_clamp;
                w_dequant_x5 = w_row5_x5_clamp;
                w_dequant_x6 = w_row5_x6_clamp;
                w_dequant_x7 = w_row5_x7_clamp;
            end
            row6: begin
                w_dequant_x0 = w_row6_x0_clamp;
                w_dequant_x1 = w_row6_x1_clamp;
                w_dequant_x2 = w_row6_x2_clamp;
                w_dequant_x3 = w_row6_x3_clamp;
                w_dequant_x4 = w_row6_x4_clamp;
                w_dequant_x5 = w_row6_x5_clamp;
                w_dequant_x6 = w_row6_x6_clamp;
                w_dequant_x7 = w_row6_x7_clamp;
            end
            row7: begin
                w_dequant_x0 = w_row7_x0_clamp;
                w_dequant_x1 = w_row7_x1_clamp;
                w_dequant_x2 = w_row7_x2_clamp;
                w_dequant_x3 = w_row7_x3_clamp;
                w_dequant_x4 = w_row7_x4_clamp;
                w_dequant_x5 = w_row7_x5_clamp;
                w_dequant_x6 = w_row7_x6_clamp;
                w_dequant_x7 = w_row7_x7_clamp;
            end
            default: begin
                w_dequant_x0 = {OWIDTH{1'b0}};
                w_dequant_x1 = {OWIDTH{1'b0}};
                w_dequant_x2 = {OWIDTH{1'b0}};
                w_dequant_x3 = {OWIDTH{1'b0}};
                w_dequant_x4 = {OWIDTH{1'b0}};
                w_dequant_x5 = {OWIDTH{1'b0}};
                w_dequant_x6 = {OWIDTH{1'b0}};
                w_dequant_x7 = {OWIDTH{1'b0}};
            end
        endcase
    end
    
    assign o_dequant_m_valid = i_dequant_s_valid;
    assign o_dequant_m_data  = {w_dequant_x0, w_dequant_x1, w_dequant_x2, w_dequant_x3, w_dequant_x4, w_dequant_x5, w_dequant_x6, w_dequant_x7};

endmodule