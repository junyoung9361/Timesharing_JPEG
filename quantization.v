module quantization
#(
    parameter IWIDTH = 12,
    parameter OWIDTH = 8
)
(
    input                 i_quant_clk,
    input                 i_quant_reset,
    input                 i_quant_s_valid,
    input  [8*IWIDTH-1:0] i_quant_s_data,
    output [2:0]          o_quant_sel,
    output                o_quant_m_valid,
    output [8*OWIDTH-1:0] o_quant_m_data 
);
    localparam row0 = 3'b000;
    localparam row1 = 3'b001;
    localparam row2 = 3'b010;
    localparam row3 = 3'b011;
    localparam row4 = 3'b100;
    localparam row5 = 3'b101;
    localparam row6 = 3'b110;
    localparam row7 = 3'b111;
    localparam PB   = 6;        //zero padding bit

    reg [2:0] r_sel;

    // Select Counter
    always@(posedge i_quant_clk) begin
        if(!i_quant_reset)
            r_sel <= 3'b0;
        else if(i_quant_s_valid)
            r_sel <= r_sel + 1'b1;
        else
            r_sel <= r_sel;
    end

    reg  signed [IWIDTH-1+PB:0] w_quant_x0;
    reg  signed [IWIDTH-1+PB:0] w_quant_x1; 
    reg  signed [IWIDTH-1+PB:0] w_quant_x2;
    reg  signed [IWIDTH-1+PB:0] w_quant_x3;
    reg  signed [IWIDTH-1+PB:0] w_quant_x4;
    reg  signed [IWIDTH-1+PB:0] w_quant_x5;
    reg  signed [IWIDTH-1+PB:0] w_quant_x6;
    reg  signed [IWIDTH-1+PB:0] w_quant_x7;

    // Input Split
    wire signed [IWIDTH-1:0] w_x0 = i_quant_s_data[8*IWIDTH-1:7*IWIDTH];
    wire signed [IWIDTH-1:0] w_x1 = i_quant_s_data[7*IWIDTH-1:6*IWIDTH];
    wire signed [IWIDTH-1:0] w_x2 = i_quant_s_data[6*IWIDTH-1:5*IWIDTH];
    wire signed [IWIDTH-1:0] w_x3 = i_quant_s_data[5*IWIDTH-1:4*IWIDTH];
    wire signed [IWIDTH-1:0] w_x4 = i_quant_s_data[4*IWIDTH-1:3*IWIDTH];
    wire signed [IWIDTH-1:0] w_x5 = i_quant_s_data[3*IWIDTH-1:2*IWIDTH];
    wire signed [IWIDTH-1:0] w_x6 = i_quant_s_data[2*IWIDTH-1:IWIDTH];
    wire signed [IWIDTH-1:0] w_x7 = i_quant_s_data[IWIDTH-1:0];

    // padding for accuracy (18, 7)
    wire signed [IWIDTH-1+PB:0] w_pad_x0 = {w_x0, {PB{1'b0}}};
    wire signed [IWIDTH-1+PB:0] w_pad_x1 = {w_x1, {PB{1'b0}}};
    wire signed [IWIDTH-1+PB:0] w_pad_x2 = {w_x2, {PB{1'b0}}};
    wire signed [IWIDTH-1+PB:0] w_pad_x3 = {w_x3, {PB{1'b0}}};
    wire signed [IWIDTH-1+PB:0] w_pad_x4 = {w_x4, {PB{1'b0}}};
    wire signed [IWIDTH-1+PB:0] w_pad_x5 = {w_x5, {PB{1'b0}}};
    wire signed [IWIDTH-1+PB:0] w_pad_x6 = {w_x6, {PB{1'b0}}};
    wire signed [IWIDTH-1+PB:0] w_pad_x7 = {w_x7, {PB{1'b0}}};

        
    
    // Division
    // row0
    wire signed [IWIDTH-1+PB:0] w_row0_x0 = {{3{w_pad_x0[IWIDTH-1+PB]}}, w_pad_x0[IWIDTH-1+PB:3]}; // Truncation bit need to 1bit Frac bit
    wire signed [IWIDTH-1+PB:0] w_row0_x1 = {{3{w_pad_x1[IWIDTH-1+PB]}}, w_pad_x1[IWIDTH-1+PB:3]};
    wire signed [IWIDTH-1+PB:0] w_row0_x2 = {{3{w_pad_x2[IWIDTH-1+PB]}}, w_pad_x2[IWIDTH-1+PB:3]};
    wire signed [IWIDTH-1+PB:0] w_row0_x3 = {{3{w_pad_x3[IWIDTH-1+PB]}}, w_pad_x3[IWIDTH-1+PB:3]};
    wire signed [IWIDTH-1+PB:0] w_row0_x4 = {{4{w_pad_x4[IWIDTH-1+PB]}}, w_pad_x4[IWIDTH-1+PB:4]};
    wire signed [IWIDTH-1+PB:0] w_row0_x5 = {{4{w_pad_x5[IWIDTH-1+PB]}}, w_pad_x5[IWIDTH-1+PB:4]};
    wire signed [IWIDTH-1+PB:0] w_row0_x6 = {{5{w_pad_x6[IWIDTH-1+PB]}}, w_pad_x6[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row0_x7 = {{5{w_pad_x7[IWIDTH-1+PB]}}, w_pad_x7[IWIDTH-1+PB:5]};

    // row1
    wire signed [IWIDTH-1+PB:0] w_row1_x0 = {{3{w_pad_x0[IWIDTH-1+PB]}}, w_pad_x0[IWIDTH-1+PB:3]};
    wire signed [IWIDTH-1+PB:0] w_row1_x1 = {{3{w_pad_x1[IWIDTH-1+PB]}}, w_pad_x1[IWIDTH-1+PB:3]};
    wire signed [IWIDTH-1+PB:0] w_row1_x2 = {{3{w_pad_x2[IWIDTH-1+PB]}}, w_pad_x2[IWIDTH-1+PB:3]};
    wire signed [IWIDTH-1+PB:0] w_row1_x3 = {{4{w_pad_x3[IWIDTH-1+PB]}}, w_pad_x3[IWIDTH-1+PB:4]};
    wire signed [IWIDTH-1+PB:0] w_row1_x4 = {{4{w_pad_x4[IWIDTH-1+PB]}}, w_pad_x4[IWIDTH-1+PB:4]};
    wire signed [IWIDTH-1+PB:0] w_row1_x5 = {{5{w_pad_x5[IWIDTH-1+PB]}}, w_pad_x5[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row1_x6 = {{6{w_pad_x6[IWIDTH-1+PB]}}, w_pad_x6[IWIDTH-1+PB:6]};
    wire signed [IWIDTH-1+PB:0] w_row1_x7 = {{7{w_pad_x7[IWIDTH-1+PB]}}, w_pad_x7[IWIDTH-1+PB:7]};

    // row2
    wire signed [IWIDTH-1+PB:0] w_row2_x0 = {{3{w_pad_x0[IWIDTH-1+PB]}}, w_pad_x0[IWIDTH-1+PB:3]};
    wire signed [IWIDTH-1+PB:0] w_row2_x1 = {{3{w_pad_x1[IWIDTH-1+PB]}}, w_pad_x1[IWIDTH-1+PB:3]};
    wire signed [IWIDTH-1+PB:0] w_row2_x2 = {{4{w_pad_x2[IWIDTH-1+PB]}}, w_pad_x2[IWIDTH-1+PB:4]};
    wire signed [IWIDTH-1+PB:0] w_row2_x3 = {{4{w_pad_x3[IWIDTH-1+PB]}}, w_pad_x3[IWIDTH-1+PB:4]};
    wire signed [IWIDTH-1+PB:0] w_row2_x4 = {{5{w_pad_x4[IWIDTH-1+PB]}}, w_pad_x4[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row2_x5 = {{5{w_pad_x5[IWIDTH-1+PB]}}, w_pad_x5[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row2_x6 = {{6{w_pad_x6[IWIDTH-1+PB]}}, w_pad_x6[IWIDTH-1+PB:6]};
    wire signed [IWIDTH-1+PB:0] w_row2_x7 = {{7{w_pad_x7[IWIDTH-1+PB]}}, w_pad_x7[IWIDTH-1+PB:7]};


    // row3
    wire signed [IWIDTH-1+PB:0] w_row3_x0 = {{4{w_pad_x0[IWIDTH-1+PB]}}, w_pad_x0[IWIDTH-1+PB:4]};
    wire signed [IWIDTH-1+PB:0] w_row3_x1 = {{4{w_pad_x1[IWIDTH-1+PB]}}, w_pad_x1[IWIDTH-1+PB:4]};
    wire signed [IWIDTH-1+PB:0] w_row3_x2 = {{4{w_pad_x2[IWIDTH-1+PB]}}, w_pad_x2[IWIDTH-1+PB:4]};
    wire signed [IWIDTH-1+PB:0] w_row3_x3 = {{4{w_pad_x3[IWIDTH-1+PB]}}, w_pad_x3[IWIDTH-1+PB:4]};
    wire signed [IWIDTH-1+PB:0] w_row3_x4 = {{5{w_pad_x4[IWIDTH-1+PB]}}, w_pad_x4[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row3_x5 = {{6{w_pad_x5[IWIDTH-1+PB]}}, w_pad_x5[IWIDTH-1+PB:6]};
    wire signed [IWIDTH-1+PB:0] w_row3_x6 = {{6{w_pad_x6[IWIDTH-1+PB]}}, w_pad_x6[IWIDTH-1+PB:6]};
    wire signed [IWIDTH-1+PB:0] w_row3_x7 = {{7{w_pad_x7[IWIDTH-1+PB]}}, w_pad_x7[IWIDTH-1+PB:7]};

    // row4
    wire signed [IWIDTH-1+PB:0] w_row4_x0 = {{4{w_pad_x0[IWIDTH-1+PB]}}, w_pad_x0[IWIDTH-1+PB:4]};
    wire signed [IWIDTH-1+PB:0] w_row4_x1 = {{4{w_pad_x1[IWIDTH-1+PB]}}, w_pad_x1[IWIDTH-1+PB:4]};
    wire signed [IWIDTH-1+PB:0] w_row4_x2 = {{5{w_pad_x2[IWIDTH-1+PB]}}, w_pad_x2[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row4_x3 = {{5{w_pad_x3[IWIDTH-1+PB]}}, w_pad_x3[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row4_x4 = {{6{w_pad_x4[IWIDTH-1+PB]}}, w_pad_x4[IWIDTH-1+PB:6]};
    wire signed [IWIDTH-1+PB:0] w_row4_x5 = {{6{w_pad_x5[IWIDTH-1+PB]}}, w_pad_x5[IWIDTH-1+PB:6]};
    wire signed [IWIDTH-1+PB:0] w_row4_x6 = {{7{w_pad_x6[IWIDTH-1+PB]}}, w_pad_x6[IWIDTH-1+PB:7]};
    wire signed [IWIDTH-1+PB:0] w_row4_x7 = {{7{w_pad_x7[IWIDTH-1+PB]}}, w_pad_x7[IWIDTH-1+PB:7]};

    // row5
    wire signed [IWIDTH-1+PB:0] w_row5_x0 = {{5{w_pad_x0[IWIDTH-1+PB]}}, w_pad_x0[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row5_x1 = {{5{w_pad_x1[IWIDTH-1+PB]}}, w_pad_x1[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row5_x2 = {{5{w_pad_x2[IWIDTH-1+PB]}}, w_pad_x2[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row5_x3 = {{6{w_pad_x3[IWIDTH-1+PB]}}, w_pad_x3[IWIDTH-1+PB:6]};
    wire signed [IWIDTH-1+PB:0] w_row5_x4 = {{7{w_pad_x4[IWIDTH-1+PB]}}, w_pad_x4[IWIDTH-1+PB:7]};
    wire signed [IWIDTH-1+PB:0] w_row5_x5 = {{7{w_pad_x5[IWIDTH-1+PB]}}, w_pad_x5[IWIDTH-1+PB:7]};
    wire signed [IWIDTH-1+PB:0] w_row5_x6 = {{7{w_pad_x6[IWIDTH-1+PB]}}, w_pad_x6[IWIDTH-1+PB:7]};
    wire signed [IWIDTH-1+PB:0] w_row5_x7 = {{7{w_pad_x7[IWIDTH-1+PB]}}, w_pad_x7[IWIDTH-1+PB:7]};

    // row6
    wire signed [IWIDTH-1+PB:0] w_row6_x0 = {{5{w_pad_x0[IWIDTH-1+PB]}}, w_pad_x0[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row6_x1 = {{5{w_pad_x1[IWIDTH-1+PB]}}, w_pad_x1[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row6_x2 = {{6{w_pad_x2[IWIDTH-1+PB]}}, w_pad_x2[IWIDTH-1+PB:6]};
    wire signed [IWIDTH-1+PB:0] w_row6_x3 = {{6{w_pad_x3[IWIDTH-1+PB]}}, w_pad_x3[IWIDTH-1+PB:6]};
    wire signed [IWIDTH-1+PB:0] w_row6_x4 = {{7{w_pad_x4[IWIDTH-1+PB]}}, w_pad_x4[IWIDTH-1+PB:7]};
    wire signed [IWIDTH-1+PB:0] w_row6_x5 = {{7{w_pad_x5[IWIDTH-1+PB]}}, w_pad_x5[IWIDTH-1+PB:7]};
    wire signed [IWIDTH-1+PB:0] w_row6_x6 = {{7{w_pad_x6[IWIDTH-1+PB]}}, w_pad_x6[IWIDTH-1+PB:7]};
    wire signed [IWIDTH-1+PB:0] w_row6_x7 = {{7{w_pad_x7[IWIDTH-1+PB]}}, w_pad_x7[IWIDTH-1+PB:7]};

    // row7
    wire signed [IWIDTH-1+PB:0] w_row7_x0 = {{5{w_pad_x0[IWIDTH-1+PB]}}, w_pad_x0[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row7_x1 = {{5{w_pad_x1[IWIDTH-1+PB]}}, w_pad_x1[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row7_x2 = {{5{w_pad_x2[IWIDTH-1+PB]}}, w_pad_x2[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row7_x3 = {{5{w_pad_x3[IWIDTH-1+PB]}}, w_pad_x3[IWIDTH-1+PB:5]};
    wire signed [IWIDTH-1+PB:0] w_row7_x4 = {{6{w_pad_x4[IWIDTH-1+PB]}}, w_pad_x4[IWIDTH-1+PB:6]};
    wire signed [IWIDTH-1+PB:0] w_row7_x5 = {{7{w_pad_x5[IWIDTH-1+PB]}}, w_pad_x5[IWIDTH-1+PB:7]};
    wire signed [IWIDTH-1+PB:0] w_row7_x6 = {{7{w_pad_x6[IWIDTH-1+PB]}}, w_pad_x6[IWIDTH-1+PB:7]};
    wire signed [IWIDTH-1+PB:0] w_row7_x7 = {{7{w_pad_x7[IWIDTH-1+PB]}}, w_pad_x7[IWIDTH-1+PB:7]};
    
    // Quantization mux
    always@(*)begin
        case(r_sel)
            row0: begin
                w_quant_x0 = w_row0_x0;
                w_quant_x1 = w_row0_x1;
                w_quant_x2 = w_row0_x2;
                w_quant_x3 = w_row0_x3;
                w_quant_x4 = w_row0_x4;
                w_quant_x5 = w_row0_x5;
                w_quant_x6 = w_row0_x6;
                w_quant_x7 = w_row0_x7;
            end
            row1: begin
                w_quant_x0 = w_row1_x0;
                w_quant_x1 = w_row1_x1;
                w_quant_x2 = w_row1_x2;
                w_quant_x3 = w_row1_x3;
                w_quant_x4 = w_row1_x4;
                w_quant_x5 = w_row1_x5;
                w_quant_x6 = w_row1_x6;
                w_quant_x7 = w_row1_x7;
            end
            row2: begin
                w_quant_x0 = w_row2_x0;
                w_quant_x1 = w_row2_x1;
                w_quant_x2 = w_row2_x2;
                w_quant_x3 = w_row2_x3;
                w_quant_x4 = w_row2_x4;
                w_quant_x5 = w_row2_x5;
                w_quant_x6 = w_row2_x6;
                w_quant_x7 = w_row2_x7;
            end
            row3: begin
                w_quant_x0 = w_row3_x0;
                w_quant_x1 = w_row3_x1;
                w_quant_x2 = w_row3_x2;
                w_quant_x3 = w_row3_x3;
                w_quant_x4 = w_row3_x4;
                w_quant_x5 = w_row3_x5;
                w_quant_x6 = w_row3_x6;
                w_quant_x7 = w_row3_x7;
            end
            row4: begin
                w_quant_x0 = w_row4_x0;
                w_quant_x1 = w_row4_x1;
                w_quant_x2 = w_row4_x2;
                w_quant_x3 = w_row4_x3;
                w_quant_x4 = w_row4_x4;
                w_quant_x5 = w_row4_x5;
                w_quant_x6 = w_row4_x6;
                w_quant_x7 = w_row4_x7;
            end
            row5: begin
                w_quant_x0 = w_row5_x0;
                w_quant_x1 = w_row5_x1;
                w_quant_x2 = w_row5_x2;
                w_quant_x3 = w_row5_x3;
                w_quant_x4 = w_row5_x4;
                w_quant_x5 = w_row5_x5;
                w_quant_x6 = w_row5_x6;
                w_quant_x7 = w_row5_x7;
            end
            row6: begin
                w_quant_x0 = w_row6_x0;
                w_quant_x1 = w_row6_x1;
                w_quant_x2 = w_row6_x2;
                w_quant_x3 = w_row6_x3;
                w_quant_x4 = w_row6_x4;
                w_quant_x5 = w_row6_x5;
                w_quant_x6 = w_row6_x6;
                w_quant_x7 = w_row6_x7;
            end
            row7: begin
                w_quant_x0 = w_row7_x0;
                w_quant_x1 = w_row7_x1;
                w_quant_x2 = w_row7_x2;
                w_quant_x3 = w_row7_x3;
                w_quant_x4 = w_row7_x4;
                w_quant_x5 = w_row7_x5;
                w_quant_x6 = w_row7_x6;
                w_quant_x7 = w_row7_x7;
            end
            default: begin
                w_quant_x0 = {IWIDTH+PB{1'b0}};
                w_quant_x1 = {IWIDTH+PB{1'b0}};
                w_quant_x2 = {IWIDTH+PB{1'b0}};
                w_quant_x3 = {IWIDTH+PB{1'b0}};
                w_quant_x4 = {IWIDTH+PB{1'b0}};
                w_quant_x5 = {IWIDTH+PB{1'b0}};
                w_quant_x6 = {IWIDTH+PB{1'b0}};
                w_quant_x7 = {IWIDTH+PB{1'b0}};
            end
        endcase
    end

    // round
    wire signed [IWIDTH-1+PB:0] w_round_x0 = ((w_quant_x0[IWIDTH-1+PB] == 1'b1 && w_quant_x0[PB:0] < 7'd65)) ? {{PB{w_quant_x0[IWIDTH-1+PB]}}, w_quant_x0[IWIDTH-1+PB:PB+1]} : w_quant_x0[IWIDTH-1+PB:PB+1] + w_quant_x0[PB];
    wire signed [IWIDTH-1+PB:0] w_round_x1 = ((w_quant_x1[IWIDTH-1+PB] == 1'b1 && w_quant_x1[PB:0] < 7'd65)) ? {{PB{w_quant_x1[IWIDTH-1+PB]}}, w_quant_x1[IWIDTH-1+PB:PB+1]} : w_quant_x1[IWIDTH-1+PB:PB+1] + w_quant_x1[PB];
    wire signed [IWIDTH-1+PB:0] w_round_x2 = ((w_quant_x2[IWIDTH-1+PB] == 1'b1 && w_quant_x2[PB:0] < 7'd65)) ? {{PB{w_quant_x2[IWIDTH-1+PB]}}, w_quant_x2[IWIDTH-1+PB:PB+1]} : w_quant_x2[IWIDTH-1+PB:PB+1] + w_quant_x2[PB];
    wire signed [IWIDTH-1+PB:0] w_round_x3 = ((w_quant_x3[IWIDTH-1+PB] == 1'b1 && w_quant_x3[PB:0] < 7'd65)) ? {{PB{w_quant_x3[IWIDTH-1+PB]}}, w_quant_x3[IWIDTH-1+PB:PB+1]} : w_quant_x3[IWIDTH-1+PB:PB+1] + w_quant_x3[PB];
    wire signed [IWIDTH-1+PB:0] w_round_x4 = ((w_quant_x4[IWIDTH-1+PB] == 1'b1 && w_quant_x4[PB:0] < 7'd65)) ? {{PB{w_quant_x4[IWIDTH-1+PB]}}, w_quant_x4[IWIDTH-1+PB:PB+1]} : w_quant_x4[IWIDTH-1+PB:PB+1] + w_quant_x4[PB];
    wire signed [IWIDTH-1+PB:0] w_round_x5 = ((w_quant_x5[IWIDTH-1+PB] == 1'b1 && w_quant_x5[PB:0] < 7'd65)) ? {{PB{w_quant_x5[IWIDTH-1+PB]}}, w_quant_x5[IWIDTH-1+PB:PB+1]} : w_quant_x5[IWIDTH-1+PB:PB+1] + w_quant_x5[PB];
    wire signed [IWIDTH-1+PB:0] w_round_x6 = ((w_quant_x6[IWIDTH-1+PB] == 1'b1 && w_quant_x6[PB:0] < 7'd65)) ? {{PB{w_quant_x6[IWIDTH-1+PB]}}, w_quant_x6[IWIDTH-1+PB:PB+1]} : w_quant_x6[IWIDTH-1+PB:PB+1] + w_quant_x6[PB];
    wire signed [IWIDTH-1+PB:0] w_round_x7 = ((w_quant_x7[IWIDTH-1+PB] == 1'b1 && w_quant_x7[PB:0] < 7'd65)) ? {{PB{w_quant_x7[IWIDTH-1+PB]}}, w_quant_x7[IWIDTH-1+PB:PB+1]} : w_quant_x7[IWIDTH-1+PB:PB+1] + w_quant_x7[PB];

    // clamp
    wire signed [OWIDTH-1:0] w_clamp_x0 = w_round_x0[OWIDTH-1:0];
    wire signed [OWIDTH-1:0] w_clamp_x1 = w_round_x1[OWIDTH-1:0];
    wire signed [OWIDTH-1:0] w_clamp_x2 = w_round_x2[OWIDTH-1:0];
    wire signed [OWIDTH-1:0] w_clamp_x3 = w_round_x3[OWIDTH-1:0];
    wire signed [OWIDTH-1:0] w_clamp_x4 = w_round_x4[OWIDTH-1:0];
    wire signed [OWIDTH-1:0] w_clamp_x5 = w_round_x5[OWIDTH-1:0];
    wire signed [OWIDTH-1:0] w_clamp_x6 = w_round_x6[OWIDTH-1:0];
    wire signed [OWIDTH-1:0] w_clamp_x7 = w_round_x7[OWIDTH-1:0];
    
    assign o_quant_sel     = r_sel;
    assign o_quant_m_valid = i_quant_s_valid;
    assign o_quant_m_data  = {w_clamp_x0, w_clamp_x1, w_clamp_x2, w_clamp_x3, w_clamp_x4, w_clamp_x5, w_clamp_x6, w_clamp_x7};

endmodule