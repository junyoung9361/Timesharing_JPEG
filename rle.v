module rle 
#(
    parameter IWIDTH = 8
)
(
    input                   i_rle_clk,
    input                   i_rle_reset,
    //Slave Interface
    input                   i_rle_s_valid,
    input  [8*8*IWIDTH-1:0] i_rle_s_data,
    //Master Interface
    input                   i_rle_m_ready,
    output                  o_rle_m_valid,
    output [IWIDTH:0]       o_rle_m_data
);
    localparam S_IDLE = 2'b00;   // Input Latch
    localparam S_RUN  = 2'b01;   // Run Level Encoding
    localparam S_DONE = 2'b10;

    reg         [1:0]            cs;
    reg         [1:0]            ns;
    reg         [5:0]            r_rle_cnt;
    reg         [8*8*IWIDTH-1:0] r_rle_s_data;
    wire signed [IWIDTH-1:0]     w_flag_in;
    wire        [IWIDTH:0]       w_flag_out;
    reg         [IWIDTH:0]       r_temp_data;
    reg         [5:0]            r_run_cnt;
    wire        [IWIDTH:0]       w_cnt_out;
    wire                         w_run_stop = (r_temp_data[IWIDTH] == 1'b1 && w_flag_out[IWIDTH] == 1'b0);
    reg                          w_valid;
    reg         [IWIDTH:0]       w_rle_out_data;

    always@(posedge i_rle_clk) begin
        if(!i_rle_reset)
            cs <= S_IDLE;
        else
            cs <= ns;
    end

    always@(*) begin
        case(cs)
            S_IDLE : ns = (i_rle_s_valid == 1'b1) ? S_RUN : S_IDLE;
            S_RUN  : ns = (r_rle_cnt == 6'd63)    ? S_DONE : S_RUN;
            S_DONE : ns = S_IDLE;
        endcase
    end

    always@(posedge i_rle_clk)  begin
        if(!i_rle_reset)
            r_rle_cnt <= 6'b0;
        else if(cs == S_RUN)
            r_rle_cnt <= r_rle_cnt + 1'b1;
        else    
            r_rle_cnt <= r_rle_cnt;
    end

    //Input Latch
    always@(posedge i_rle_clk) begin
        if(!i_rle_reset)
            r_rle_s_data <= {8*8*IWIDTH{1'b0}};
        else if(i_rle_s_valid)
            r_rle_s_data <= i_rle_s_data;
        else
            r_rle_s_data <= r_rle_s_data;
    end

    //Input Select
    assign w_flag_in = r_rle_s_data[(8*8*IWIDTH - 1) - (r_rle_cnt * IWIDTH) -: IWIDTH];

    //Flag Generation
    assign w_flag_out = (w_flag_in == 8'b0) ? {1'b1, w_flag_in} : {1'b0, w_flag_in};

    // F/F temp data
    always@(posedge i_rle_clk) begin
        if(!i_rle_reset)
            r_temp_data <= 9'b0;
        else if(cs == S_IDLE)
            r_temp_data <= 9'b0;
        else if(cs == S_RUN)
            r_temp_data <= w_flag_out;
        else
            r_temp_data <= r_temp_data;
    end

    // Valid Definition
    always@(*) begin
        if(cs == S_RUN && r_rle_cnt == 6'b0)
            w_valid = 1'b0;
        else if((cs == S_RUN && ((r_temp_data[IWIDTH] == 1'b0) || w_run_stop)) || cs == S_DONE)   // value or run stop 
            w_valid = 1'b1;
        else
            w_valid = 1'b0;
    end

    // Run counter
    always@(posedge i_rle_clk) begin
        if(!i_rle_reset)
            r_run_cnt <= 6'b0;
        else if(w_run_stop || cs == S_IDLE)      // Run Stop -> Reset Count
            r_run_cnt <= 6'b0;
        else if(cs == S_RUN && r_temp_data[IWIDTH] == 1'b1 && w_flag_out[IWIDTH] == 1'b1)  // Run
            r_run_cnt <= r_run_cnt + 1'b1;
        else
            r_run_cnt <= r_run_cnt;
    end

    // Output Mux
    always@(*) begin
        if(r_temp_data[IWIDTH] == 1'b0)
            w_rle_out_data = r_temp_data;
        else if(w_run_stop || (r_temp_data[IWIDTH] && cs == S_DONE))
            w_rle_out_data = w_cnt_out;
        else
            w_rle_out_data = 9'b0;
    end

    assign w_cnt_out     = {1'b1, 2'b0, r_run_cnt};
    assign o_rle_m_valid = w_valid;
    assign o_rle_m_data  = w_rle_out_data;

endmodule