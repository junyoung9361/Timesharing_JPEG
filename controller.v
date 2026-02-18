module controller (
    input             clk,
    input             reset,
    input             i_zz_rle_m_valid,
    input             i_zz_isram_m_valid,     // Concat -> Input SRAM Valid Signal
    input             i_out_ff_s_valid,
    //Valid 
    output            o_in_ff_s_valid,
    output            o_in_ff_m_valid,
    // Input SRAM Interface
    output     [14:0] o_isram_addr,
    output            o_isram_nce,
    output            o_isram_nwrt,
    // Output SRAM Interface
    output     [14:0] o_osram_addr,
    output            o_osram_nce,
    output            o_osram_nwrt,
    //Control Signal
    output            o_flow_sel            // 0: Forward, 1:Inverse  
);

    localparam S_IDLE  = 3'b000;
    localparam S_READ  = 3'b001;
    localparam S_FORW  = 3'b010;
    localparam S_WRITE = 3'b011;
    localparam S_INVR  = 3'b100;
    localparam S_DONE  = 3'b101;

    reg [2:0]  cs;
    reg [2:0]  ns;
    reg        w_isram_nce;
    reg        w_isram_nwrt;
    reg        w_osram_nce;
    reg        w_osram_nwrt;
    wire       w_isram_m_valid;
    reg        r_in_ff_s_valid;
    reg        r_in_ff_m_valid;
    reg [14:0] r_iaddr_cnt;
    reg [14:0] r_oaddr_cnt;
    reg [2:0]  r_cnt;
    reg        r_out_ff_m_valid;

    wire w_isram_write = ~i_zz_isram_m_valid;
    
    // FSM
    always@(posedge clk) begin
        if(!reset)
            cs <= S_IDLE;
        else
            cs <= ns;
    end

    // State Transition Condition & SRAM Interface
    always@(*) begin
        case(cs)
            S_IDLE: begin
                ns = S_READ;
                w_isram_nce  = 1'b1;     //Input SRAM Disable
                w_isram_nwrt = 1'b1;
                w_osram_nce  = 1'b1;
                w_osram_nwrt = 1'b1;
            end
            S_READ: begin
                ns = (r_cnt == 3'd7) ? S_FORW : S_READ;
                w_isram_nce  = 1'b0;     // Input SRAM Enable
                w_isram_nwrt = 1'b1;     // Input SRAM READ
                w_osram_nce  = 1'b1;
                w_osram_nwrt = 1'b1;
            end
            S_FORW : begin
                ns = (i_zz_rle_m_valid) ? S_WRITE : S_FORW;
                w_isram_nce  = 1'b1;     //Input SRAM Disable
                w_isram_nwrt = 1'b1;
                w_osram_nce  = 1'b1;
                w_osram_nwrt = 1'b1;
            end  
            S_WRITE: begin
                ns = (r_iaddr_cnt == 15'd28799 && i_zz_isram_m_valid) ? S_INVR : (r_cnt == 3'd7 && i_zz_isram_m_valid) ? S_READ : S_WRITE;
                w_isram_nce  = w_isram_write;  //Input SRAM Enable
                w_isram_nwrt = w_isram_write;  // Input SRAM WRITE
                w_osram_nce  = 1'b1;
                w_osram_nwrt = 1'b1;
            end
            S_INVR: begin
                ns = (r_oaddr_cnt == 15'd28799) ? S_DONE : S_INVR;
                w_isram_nce  = 1'b0;           //Input SRAM Enable
                w_isram_nwrt = 1'b1;           //Input SRAM READ
                w_osram_nce  = ~r_out_ff_m_valid;
                w_osram_nwrt = ~r_out_ff_m_valid;  
            end 
            S_DONE: begin
                ns = S_IDLE;
                w_isram_nce  = 1'b1;           //Input SRAM Enable
                w_isram_nwrt = 1'b1;           //Input SRAM READ
                w_osram_nce  = 1'b1;
                w_osram_nwrt = 1'b1;  
            end 
            default: begin
                ns = S_IDLE;
                w_isram_nce  = 1'b1; 
                w_isram_nwrt = 1'b1;  
                w_osram_nce  = 1'b1;
                w_osram_nwrt = 1'b1;  
            end
        endcase
    end

    // Block Counter
    always@(posedge clk) begin
        if(!reset)
            r_cnt <= 3'b000;
        else if(cs == S_READ || (cs == S_WRITE && i_zz_isram_m_valid))
            r_cnt <= r_cnt + 1;
        else
            r_cnt <= r_cnt;
    end

    // Input SRAM Address counter
    always@(posedge clk) begin
        if(!reset)
            r_iaddr_cnt <= 15'b0;
        else if(cs == S_WRITE && r_iaddr_cnt == 15'd28799 && i_zz_isram_m_valid)
            r_iaddr_cnt <= 15'b0;
        else if(cs == S_READ || (cs == S_WRITE && i_zz_isram_m_valid) || cs == S_INVR)
            r_iaddr_cnt <= r_iaddr_cnt + 1;
        else if(i_zz_rle_m_valid)
            r_iaddr_cnt <= r_iaddr_cnt - 4'b1000;
        else
            r_iaddr_cnt <= r_iaddr_cnt;
    end

    // Input SRAM Valid
    assign w_isram_m_valid = (w_isram_nce == 1'b0 && w_isram_nwrt == 1'b1) ? 1'b1 : 1'b0;
    
    // Input F/F Slave valid
    always@(posedge clk) begin
        if(!reset)
            r_in_ff_s_valid <= 1'b0;
        else
            r_in_ff_s_valid <= w_isram_m_valid;
    end

    // Input F/F Master valid
    always@(posedge clk) begin
        if(!reset)
            r_in_ff_m_valid <= 1'b0;
        else
            r_in_ff_m_valid <= r_in_ff_s_valid;
    end

    // Output SRAM Address counter
    always@(posedge clk) begin
        if(!reset)
            r_oaddr_cnt <= 15'b0;
        else if(cs == S_IDLE)
            r_oaddr_cnt <= 15'b0;
        else if(cs == S_INVR && r_out_ff_m_valid)
            r_oaddr_cnt <= r_oaddr_cnt + 1'b1;
        else
            r_oaddr_cnt <= r_oaddr_cnt;
    end

    always@(posedge clk) begin
        if(!reset)
            r_out_ff_m_valid <= 1'b0;
        else if(i_out_ff_s_valid)
            r_out_ff_m_valid <= i_out_ff_s_valid;
        else
            r_out_ff_m_valid <= r_out_ff_m_valid;
    end
 
    assign o_in_ff_s_valid = r_in_ff_s_valid;
    assign o_in_ff_m_valid = r_in_ff_m_valid;
    assign o_isram_nce     = w_isram_nce;
    assign o_isram_nwrt    = w_isram_nwrt;
    assign o_isram_addr    = r_iaddr_cnt;
    assign o_osram_nce     = w_osram_nce;
    assign o_osram_nwrt    = w_osram_nwrt;
    assign o_osram_addr    = r_oaddr_cnt;
    assign o_flow_sel      = (cs == S_INVR || cs == S_WRITE) ? 1'b1 : 1'b0;

endmodule