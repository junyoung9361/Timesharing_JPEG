module zigzag
#(
    parameter IWIDTH = 8
)
(
    input                   i_zz_clk,
    input                   i_zz_reset,
    //Slave Interface
    input                   i_zz_quant_s_valid,
    input                   i_zz_cc_s_valid,
    input  [8*IWIDTH-1:0]   i_zz_s_data,
    //Master Interface
    output                  o_zz_rle_m_valid,
    output [8*8*IWIDTH-1:0] o_zz_rle_m_data,
    output                  o_zz_isram_m_valid,
    output [8*IWIDTH-1:0]   o_zz_isram_m_data
);

    localparam S_IDLE  = 3'b000;
    localparam S_FORW  = 3'b001;
    localparam S_INVR  = 3'b010;
    localparam S_WRITE = 3'b011;
    localparam S_DONE  = 3'b100;

    localparam row0 = 3'b000;
    localparam row1 = 3'b001;
    localparam row2 = 3'b010;
    localparam row3 = 3'b011;
    localparam row4 = 3'b100;
    localparam row5 = 3'b101;
    localparam row6 = 3'b110;
    localparam row7 = 3'b111;

    reg [2:0] cs;
    reg [2:0] ns;
    reg [2:0] r_valid_cnt;

    always@(posedge i_zz_clk) begin
        if(!i_zz_reset)
            cs <= S_IDLE;
        else
            cs <= ns;
    end

    always@(*) begin
        case(cs)
                S_IDLE : begin
                    if(i_zz_quant_s_valid)
                        ns = S_FORW;
                    else if(i_zz_cc_s_valid)
                        ns = S_INVR;
                    else   
                        ns = S_IDLE;
                end 
                S_FORW : ns = (r_valid_cnt == 3'd7) ? S_DONE : S_FORW;
                S_INVR : ns = (r_valid_cnt == 3'd7 && i_zz_cc_s_valid) ? S_WRITE: S_INVR;
                S_WRITE: ns = (r_valid_cnt == 3'd7) ? S_IDLE : S_WRITE;
                S_DONE : ns = S_IDLE;
                default: ns = S_IDLE;
        endcase
    end

    always@(posedge i_zz_clk) begin
        if(!i_zz_reset)
            r_valid_cnt <= 3'b0;
        else if(cs == S_IDLE && (i_zz_quant_s_valid || i_zz_cc_s_valid))
            r_valid_cnt <= r_valid_cnt + 1'b1;
        else if(cs == S_FORW && i_zz_quant_s_valid)
            r_valid_cnt <= r_valid_cnt + 1'b1;
        else if(cs == S_INVR && i_zz_cc_s_valid)
            r_valid_cnt <= r_valid_cnt + 1'b1;
        else if(cs == S_WRITE)
            r_valid_cnt <= r_valid_cnt + 1'b1;
        else 
            r_valid_cnt <= r_valid_cnt;
    end

    //Input Split
    wire signed [IWIDTH-1:0] w_x0 = i_zz_s_data[8*IWIDTH-1:7*IWIDTH];
    wire signed [IWIDTH-1:0] w_x1 = i_zz_s_data[7*IWIDTH-1:6*IWIDTH];
    wire signed [IWIDTH-1:0] w_x2 = i_zz_s_data[6*IWIDTH-1:5*IWIDTH];
    wire signed [IWIDTH-1:0] w_x3 = i_zz_s_data[5*IWIDTH-1:4*IWIDTH];
    wire signed [IWIDTH-1:0] w_x4 = i_zz_s_data[4*IWIDTH-1:3*IWIDTH];
    wire signed [IWIDTH-1:0] w_x5 = i_zz_s_data[3*IWIDTH-1:2*IWIDTH];
    wire signed [IWIDTH-1:0] w_x6 = i_zz_s_data[2*IWIDTH-1:IWIDTH];
    wire signed [IWIDTH-1:0] w_x7 = i_zz_s_data[IWIDTH-1:0];

    reg [IWIDTH-1:0] array [0:7][0:7];
    
    // Matrix Latch
    always@(posedge i_zz_clk) begin
        if(!i_zz_reset) begin
            array[0][0] <= {IWIDTH{1'b0}};
            array[0][1] <= {IWIDTH{1'b0}};
            array[0][2] <= {IWIDTH{1'b0}};
            array[0][3] <= {IWIDTH{1'b0}};
            array[0][4] <= {IWIDTH{1'b0}};
            array[0][5] <= {IWIDTH{1'b0}};
            array[0][6] <= {IWIDTH{1'b0}};
            array[0][7] <= {IWIDTH{1'b0}};
            array[1][0] <= {IWIDTH{1'b0}};
            array[1][1] <= {IWIDTH{1'b0}};
            array[1][2] <= {IWIDTH{1'b0}};
            array[1][3] <= {IWIDTH{1'b0}};
            array[1][4] <= {IWIDTH{1'b0}};
            array[1][5] <= {IWIDTH{1'b0}};
            array[1][6] <= {IWIDTH{1'b0}};
            array[1][7] <= {IWIDTH{1'b0}};
            array[2][0] <= {IWIDTH{1'b0}};
            array[2][1] <= {IWIDTH{1'b0}};
            array[2][2] <= {IWIDTH{1'b0}};
            array[2][3] <= {IWIDTH{1'b0}};
            array[2][4] <= {IWIDTH{1'b0}};
            array[2][5] <= {IWIDTH{1'b0}};
            array[2][6] <= {IWIDTH{1'b0}};
            array[2][7] <= {IWIDTH{1'b0}};
            array[3][0] <= {IWIDTH{1'b0}};
            array[3][1] <= {IWIDTH{1'b0}};
            array[3][2] <= {IWIDTH{1'b0}};
            array[3][3] <= {IWIDTH{1'b0}};
            array[3][4] <= {IWIDTH{1'b0}};
            array[3][5] <= {IWIDTH{1'b0}};
            array[3][6] <= {IWIDTH{1'b0}};
            array[3][7] <= {IWIDTH{1'b0}};
            array[4][0] <= {IWIDTH{1'b0}};
            array[4][1] <= {IWIDTH{1'b0}};
            array[4][2] <= {IWIDTH{1'b0}};
            array[4][3] <= {IWIDTH{1'b0}};
            array[4][4] <= {IWIDTH{1'b0}};
            array[4][5] <= {IWIDTH{1'b0}};
            array[4][6] <= {IWIDTH{1'b0}};
            array[4][7] <= {IWIDTH{1'b0}};
            array[5][0] <= {IWIDTH{1'b0}};
            array[5][1] <= {IWIDTH{1'b0}};
            array[5][2] <= {IWIDTH{1'b0}};
            array[5][3] <= {IWIDTH{1'b0}};
            array[5][4] <= {IWIDTH{1'b0}};
            array[5][5] <= {IWIDTH{1'b0}};
            array[5][6] <= {IWIDTH{1'b0}};
            array[5][7] <= {IWIDTH{1'b0}};
            array[6][0] <= {IWIDTH{1'b0}};
            array[6][1] <= {IWIDTH{1'b0}};
            array[6][2] <= {IWIDTH{1'b0}};
            array[6][3] <= {IWIDTH{1'b0}};
            array[6][4] <= {IWIDTH{1'b0}};
            array[6][5] <= {IWIDTH{1'b0}};
            array[6][6] <= {IWIDTH{1'b0}};
            array[6][7] <= {IWIDTH{1'b0}};
            array[7][0] <= {IWIDTH{1'b0}};
            array[7][1] <= {IWIDTH{1'b0}};
            array[7][2] <= {IWIDTH{1'b0}};
            array[7][3] <= {IWIDTH{1'b0}};
            array[7][4] <= {IWIDTH{1'b0}};
            array[7][5] <= {IWIDTH{1'b0}};
            array[7][6] <= {IWIDTH{1'b0}};
            array[7][7] <= {IWIDTH{1'b0}};
        end else if(i_zz_quant_s_valid || i_zz_cc_s_valid) begin
            array[r_valid_cnt][0] <= w_x0;
            array[r_valid_cnt][1] <= w_x1;
            array[r_valid_cnt][2] <= w_x2;
            array[r_valid_cnt][3] <= w_x3;
            array[r_valid_cnt][4] <= w_x4;
            array[r_valid_cnt][5] <= w_x5;
            array[r_valid_cnt][6] <= w_x6;
            array[r_valid_cnt][7] <= w_x7;
        end else begin
            array[r_valid_cnt][0] <= array[r_valid_cnt][0];
            array[r_valid_cnt][1] <= array[r_valid_cnt][1];
            array[r_valid_cnt][2] <= array[r_valid_cnt][2];
            array[r_valid_cnt][3] <= array[r_valid_cnt][3];
            array[r_valid_cnt][4] <= array[r_valid_cnt][4];
            array[r_valid_cnt][5] <= array[r_valid_cnt][5];
            array[r_valid_cnt][6] <= array[r_valid_cnt][6];
            array[r_valid_cnt][7] <= array[r_valid_cnt][7];
        end
    end
    
    wire [8*IWIDTH-1:0] w_inv_zz_row0;
    wire [8*IWIDTH-1:0] w_inv_zz_row1;
    wire [8*IWIDTH-1:0] w_inv_zz_row2;
    wire [8*IWIDTH-1:0] w_inv_zz_row3;
    wire [8*IWIDTH-1:0] w_inv_zz_row4;
    wire [8*IWIDTH-1:0] w_inv_zz_row5;
    wire [8*IWIDTH-1:0] w_inv_zz_row6;
    wire [8*IWIDTH-1:0] w_inv_zz_row7;

    reg  [8*IWIDTH-1:0] w_zz_isram_m_data;
    
    assign w_inv_zz_row0 = {array[0][0], array[0][2], array[0][3], array[1][1], array[1][2], array[2][4], array[2][5], array[4][3]};
    assign w_inv_zz_row1 = {array[0][1], array[0][4], array[1][0], array[1][3], array[2][3], array[2][6], array[4][2], array[4][4]};
    assign w_inv_zz_row2 = {array[0][5], array[0][7], array[1][4], array[2][2], array[2][7], array[4][1], array[4][5], array[6][0]};
    assign w_inv_zz_row3 = {array[0][6], array[1][5], array[2][1], array[3][0], array[4][0], array[4][6], array[5][7], array[6][1]};
    assign w_inv_zz_row4 = {array[1][6], array[2][0], array[3][1], array[3][7], array[4][7], array[5][6], array[6][2], array[7][1]};
    assign w_inv_zz_row5 = {array[1][7], array[3][2], array[3][6], array[5][0], array[5][5], array[6][3], array[7][0], array[7][2]};
    assign w_inv_zz_row6 = {array[3][3], array[3][5], array[5][1], array[5][4], array[6][4], array[6][7], array[7][3], array[7][6]};
    assign w_inv_zz_row7 = {array[3][4], array[5][2], array[5][3], array[6][5], array[6][6], array[7][4], array[7][5], array[7][7]};
    

    always@(*) begin
        case(r_valid_cnt)
            row0: w_zz_isram_m_data = w_inv_zz_row0;
            row1: w_zz_isram_m_data = w_inv_zz_row1;
            row2: w_zz_isram_m_data = w_inv_zz_row2;
            row3: w_zz_isram_m_data = w_inv_zz_row3;
            row4: w_zz_isram_m_data = w_inv_zz_row4;
            row5: w_zz_isram_m_data = w_inv_zz_row5;
            row6: w_zz_isram_m_data = w_inv_zz_row6;
            row7: w_zz_isram_m_data = w_inv_zz_row7;
        endcase
    end

    assign o_zz_rle_m_valid = (cs == S_DONE);
    assign o_zz_rle_m_data = {array[0][0], array[1][0], array[0][1], array[0][2], array[1][1], array[2][0], array[3][0], array[2][1],
                              array[1][2], array[0][3], array[0][4], array[1][3], array[2][2], array[3][1], array[4][0], array[5][0],
                              array[4][1], array[3][2], array[2][3], array[1][4], array[0][5], array[0][6], array[1][5], array[2][4],
                              array[3][3], array[4][2], array[5][1], array[6][0], array[7][0], array[6][1], array[5][2], array[4][3],
                              array[3][4], array[2][5], array[1][6], array[0][7], array[1][7], array[2][6], array[3][5], array[4][4],
                              array[5][3], array[6][2], array[7][1], array[7][2], array[6][3], array[5][4], array[4][5], array[3][6],
                              array[2][7], array[3][7], array[4][6], array[5][5], array[6][4], array[7][3], array[7][4], array[6][5],
                              array[5][6], array[4][7], array[5][7], array[6][6], array[7][5], array[7][6], array[6][7], array[7][7]};
    assign o_zz_isram_m_valid = (cs == S_WRITE);
    assign o_zz_isram_m_data  = w_zz_isram_m_data;

endmodule