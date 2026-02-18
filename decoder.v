module decoder
#(
    parameter IWIDTH = 8
)
(
    input                      i_dec_clk,
    input                      i_dec_reset,
    // Slave Interface
    output                     o_dec_s_done,
    output                     o_dec_s_ready,
    input                      i_dec_s_valid,
    input         [IWIDTH:0]   i_dec_s_data,
    // Master Interface
    output                     o_dec_m_valid,
    output signed [IWIDTH-1:0] o_dec_m_data
);

    localparam S_IDLE = 2'b00;
    localparam S_RUN  = 2'b01;
    localparam S_ZERO = 2'b10;

    reg         [1:0]         cs;
    reg         [1:0]         ns;
    wire                      w_flag  = i_dec_s_data[IWIDTH];
    wire signed [IWIDTH-1:0]  w_value = i_dec_s_data[IWIDTH-1:0];

    reg  signed [IWIDTH:0]    r_temp_data;
    reg                       r_flag;
    reg  signed [IWIDTH-1:0]  r_value;   
    reg                       r_dec_s_valid;
    reg                       w_dec_m_valid;
    reg         [5:0]         r_dec_m_valid_cnt;
    reg                       w_dec_s_ready;

    always@(posedge i_dec_clk) begin
        if(!i_dec_reset)
            cs <= S_IDLE;
        else  
            cs <= ns;
    end

    always@(*) begin
        case(cs)
            S_IDLE : ns = (i_dec_s_valid) ? ((w_flag) ? S_ZERO : S_RUN) : S_IDLE;
            S_RUN  : ns = (w_flag == 1'b1) ? S_ZERO : S_RUN;
            S_ZERO : ns = (r_dec_m_valid_cnt == 6'd63) ? S_IDLE : (w_flag == 1'b0 && r_value == {IWIDTH{1'b0}}) ? S_RUN : S_ZERO;
        endcase
    end

    // Input Value F/F
    always@(posedge i_dec_clk) begin
        if(!i_dec_reset)
            r_value <= {IWIDTH{1'b0}};
        else if(cs == S_ZERO)
            if(w_flag == 1'b0 && r_value == {IWIDTH{1'b0}})
                r_value <= w_value;
            else
                r_value <= r_value - 1'b1;
        else if(i_dec_s_valid)
            r_value <= w_value;
        else
            r_value <= r_value;
    end

    // Input Flag F/F
    always@(posedge i_dec_clk) begin
        if(!i_dec_reset)
            r_flag <= 1'b0;
        else if(cs == S_ZERO)
            if(w_flag == 1'b0 && r_value == {IWIDTH{1'b0}})
                r_flag <= w_flag;
            else
                r_flag <= r_flag;
        else if(i_dec_s_valid)
            r_flag <= w_flag;
        else
            r_flag <= r_value;
    end

    // Valid Counter
    always@(posedge i_dec_clk) begin
        if(!i_dec_reset)
            r_dec_m_valid_cnt <= 6'b0;
        else if(w_dec_m_valid)
            r_dec_m_valid_cnt <= r_dec_m_valid_cnt + 1'b1;
        else
            r_dec_m_valid_cnt <= r_dec_m_valid_cnt;
    end

    // Input Valid F/F
    always@(posedge i_dec_clk) begin
        if(!i_dec_reset)
            r_dec_s_valid <= 1'b0;
        else
            r_dec_s_valid <= i_dec_s_valid;
    end

    // To Master Valid 
    always@(*) begin
        if(cs == S_RUN)
            w_dec_m_valid = r_dec_s_valid;
        else if(cs == S_ZERO)
            w_dec_m_valid = 1'b1;
        else
            w_dec_m_valid = 1'b0;
    end

    // To Slave Ready
    always@(*) begin
        if(cs == S_IDLE)
            w_dec_s_ready = 1'b1;
        else if(cs == S_RUN)
            if(w_flag == 1'b1 && w_value != {IWIDTH{1'b0}}) 
                w_dec_s_ready = 1'b0;
            else
                w_dec_s_ready = 1'b1;
        else if(cs == S_ZERO)
            if(w_flag == 1'b0 && r_value == {IWIDTH{1'b0}})
                w_dec_s_ready = 1'b1;
            else if(w_flag == 1'b1 && r_value == 8'b1)
                w_dec_s_ready = 1'b1;
            else
                w_dec_s_ready = 1'b0;
        else
            w_dec_s_ready = 1'b0;
    end

    assign o_dec_s_ready = w_dec_s_ready;
    assign o_dec_m_valid = w_dec_m_valid;
    assign o_dec_m_data  = (cs == S_RUN) ? r_value : {IWIDTH{1'b0}};
    assign o_dec_s_done  = (r_dec_m_valid_cnt == 6'd63);
    

endmodule