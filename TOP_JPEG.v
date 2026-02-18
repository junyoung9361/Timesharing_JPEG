module TOP_JPEG
#(
    parameter IWIDTH = 8,   // Input data width
    parameter OWIDTH = 12   // 2D DCT Output data width
)
(
    input                 clk,
    input                 reset,
    
    //Input SRAM Interface
    input  [8*IWIDTH-1:0] i_isram_data,  // Input SRAM output data
    output [8*IWIDTH-1:0] o_isram_data,  // Input SRAM input data
    output [14:0]         o_isram_addr,
    output                o_isram_nce,
    output                o_isram_nwrt,
    //Output SRAM Interface
    output [8*IWIDTH-1:0] o_osram_data,  // Output SRAM input data
    output [14:0]         o_osram_addr,
    output                o_osram_nce,
    output                o_osram_nwrt
);

    // Input, Output F/F 
    reg  [8*IWIDTH-1:0]   r_idata;
    reg  [8*IWIDTH-1:0]   r_odata;

    // Control Signal
    wire                  w_flow_sel;

    //HandShake Interface && Data
    // Input F/F
    wire                  w_in_ff_s_valid;
    wire                  w_in_ff_m_valid;
    
    //1D DCT
    reg                   w_1D_dct_s_valid;
    reg  [8*IWIDTH-1:0]   w_1D_dct_s_data;
    wire                  w_1D_dct_m_valid;
    wire [8*OWIDTH-1:0]   w_1D_dct_m_data;
    
    //2D DCT
    reg                   w_2D_dct_s_valid;
    reg  [8*OWIDTH-1:0]   w_2D_dct_s_data;
    wire                  w_2D_dct_m_valid;
    wire [8*OWIDTH-1:0]   w_2D_dct_m_data;

    //TP mem
    wire                  w_tp_s_valid;
    wire [8*OWIDTH-1:0]   w_tp_s_data;
    wire                  w_tp_m_valid;
    wire [8*OWIDTH-1:0]   w_tp_m_data;

    //Quantization 
    reg                   w_quant_s_valid;
    reg  [8*OWIDTH-1:0]   w_quant_s_data;
    wire [2:0]            w_quant_sel;
    wire                  w_quant_m_valid;
    wire [8*IWIDTH-1:0]   w_quant_m_data;

    //Zigzag
    wire [8*IWIDTH-1:0]   w_zz_s_data;
    wire                  w_zz_rle_m_valid;
    wire [8*8*IWIDTH-1:0] w_zz_rle_m_data;
    wire                  w_zz_isram_m_valid;
    wire [8*IWIDTH-1:0]   w_zz_isram_m_data;

    //Run-Level Encoding
    wire                  w_rle_m_valid;
    wire [IWIDTH:0]       w_rle_m_data;    

    //FIFO
    wire                  w_fifo_s_ready;
    wire                  w_fifo_m_valid;
    wire [IWIDTH:0]       w_fifo_m_data;

    //Decoder
    wire                  w_dec_s_done;
    wire                  w_dec_s_ready;
    wire                  w_dec_m_valid;
    wire [IWIDTH-1:0]     w_dec_m_data;

    //Concat
    wire                  w_cc_m_valid;
    wire [8*IWIDTH-1:0]   w_cc_m_data;

    //Quantization 
    reg                   w_dequant_s_valid;
    reg  [8*IWIDTH-1:0]   w_dequant_s_data;
    wire                  w_dequant_m_valid;
    wire [8*OWIDTH-1:0]   w_dequant_m_data;

    //1D IDCT
    wire                  w_1D_idct_m_valid;
    wire [8*OWIDTH-1:0]   w_1D_idct_m_data;

    //2D IDCT
    reg                   w_2D_idct_s_valid;
    reg  [8*OWIDTH-1:0]   w_2D_idct_s_data;
    wire                  w_2D_idct_m_valid;
    wire [8*IWIDTH-1:0]   w_2D_idct_m_data;


//////////////////////////Controller Instance//////////////////////////
    controller controller_inst (
        .clk                (clk),
        .reset              (reset),
        .i_zz_rle_m_valid   (w_zz_rle_m_valid),
        .i_zz_isram_m_valid (w_zz_isram_m_valid),
        .i_out_ff_s_valid   (w_2D_idct_m_valid),
        .o_in_ff_s_valid    (w_in_ff_s_valid),
        .o_in_ff_m_valid    (w_in_ff_m_valid),
        .o_isram_addr       (o_isram_addr),
        .o_isram_nce        (o_isram_nce),
        .o_isram_nwrt       (o_isram_nwrt),
        .o_osram_addr       (o_osram_addr),
        .o_osram_nce        (o_osram_nce),
        .o_osram_nwrt       (o_osram_nwrt),
        .o_flow_sel         (w_flow_sel)
    );

    // Input F/F
    always@(posedge clk) begin
        if(!reset)
            r_idata <= {8*IWIDTH{1'b0}};
        else if(w_in_ff_s_valid)
            r_idata <= i_isram_data;
        else
            r_idata <= r_idata;
    end

    // Input F/F Data Demux
    always@(*) begin
        if(w_flow_sel) begin
            w_dequant_s_data = r_idata;
            w_1D_dct_s_data = {IWIDTH{1'b0}};
        end else begin
            w_dequant_s_data = {IWIDTH{1'b0}};
            w_1D_dct_s_data = r_idata;
        end
    end

    // Input F/F Valid Demux
    always@(*) begin
        if(w_flow_sel) begin
            w_dequant_s_valid = w_in_ff_m_valid;
            w_1D_dct_s_valid  = 1'b0;
        end else begin
            w_dequant_s_valid = 1'b0;
            w_1D_dct_s_valid  = w_in_ff_m_valid;
        end
    end

/************************************************************************/
/*                             Share Module                             */
/************************************************************************/
//////////////////////////TP Memory instance//////////////////////////
    //Input Mux
    assign w_tp_s_data  = (w_flow_sel) ? w_1D_idct_m_data : w_1D_dct_m_data;

    // Input Valid Mux
    assign w_tp_s_valid = (w_flow_sel) ? w_1D_idct_m_valid : w_1D_dct_m_valid;

    TPmem_sys #(
        .IWIDTH(OWIDTH)
    ) tp_mem_inst (
        .i_tp_clk     (clk),
        .i_tp_reset   (reset),
        .i_tp_s_valid (w_tp_s_valid),
        .i_tp_s_data  (w_tp_s_data),
        .o_tp_m_valid (w_tp_m_valid),
        .o_tp_m_data  (w_tp_m_data)
    );

    // Output Data Demux
    always@(*) begin
        if(w_flow_sel) begin
            w_2D_idct_s_data = w_tp_m_data;
            w_2D_dct_s_data   = {OWIDTH{1'b0}};
        end else begin
            w_2D_idct_s_data = {OWIDTH{1'b0}};
            w_2D_dct_s_data   = w_tp_m_data;
        end
    end

    // Output Valid Demux
    always@(*) begin
        if(w_flow_sel) begin
            w_2D_idct_s_valid = w_tp_m_valid;
            w_2D_dct_s_valid  = 1'b0;
        end else begin
            w_2D_idct_s_valid = 1'b0;
            w_2D_dct_s_valid  = w_tp_m_valid;
        end
    end

//////////////////////////Zigzag instance//////////////////////////
    //Input Mux
    assign w_zz_s_data = (w_flow_sel) ? w_cc_m_data : w_quant_m_data;

    zigzag #(
        .IWIDTH(IWIDTH)
    ) zigzag_inst (
        .i_zz_clk          (clk),
        .i_zz_reset        (reset),
        .i_zz_quant_s_valid(w_quant_m_valid),
        .i_zz_cc_s_valid   (w_cc_m_valid),
        .i_zz_s_data       (w_zz_s_data),
        .o_zz_rle_m_valid  (w_zz_rle_m_valid),
        .o_zz_rle_m_data   (w_zz_rle_m_data),
        .o_zz_isram_m_valid(w_zz_isram_m_valid),
        .o_zz_isram_m_data (w_zz_isram_m_data)
    );

/************************************************************************/
/*                                ENCODER                               */
/************************************************************************/
//////////////////////////1D DCT Instance//////////////////////////
    dct #(
        .IWIDTH(IWIDTH),
        .OWIDTH(OWIDTH)
    ) dct_1d_inst (
        .i_dct_clk    (clk),
        .i_dct_reset  (reset),
        .i_dct_s_valid(w_1D_dct_s_valid),
        .i_dct_s_data (w_1D_dct_s_data),
        .o_dct_m_valid(w_1D_dct_m_valid),
        .o_dct_m_data (w_1D_dct_m_data)
    );

//////////////////////////2D DCT Instance//////////////////////////
    dct_trunc #(
        .IWIDTH(IWIDTH),
        .OWIDTH(OWIDTH)
    ) dct_2d_inst (
        .i_dct_clk    (clk),
        .i_dct_reset  (reset),
        .i_dct_s_valid(w_2D_dct_s_valid),
        .i_dct_s_data (w_2D_dct_s_data),
        .o_dct_m_valid(w_2D_dct_m_valid),
        .o_dct_m_data (w_2D_dct_m_data)
    );

//////////////////////////Quantization instance//////////////////////////
    quantization #(
        .IWIDTH(OWIDTH),
        .OWIDTH(IWIDTH)
    ) quant_inst (
        .i_quant_clk    (clk),
        .i_quant_reset  (reset),
        .i_quant_s_valid(w_2D_dct_m_valid),
        .i_quant_s_data (w_2D_dct_m_data),
        .o_quant_sel    (w_quant_sel),
        .o_quant_m_valid(w_quant_m_valid),
        .o_quant_m_data (w_quant_m_data)
    );

///////////////////Run Level Encoding instance///////////////////
    rle #(
        .IWIDTH(IWIDTH)
    ) rle_inst (
        .i_rle_clk    (clk),
        .i_rle_reset  (reset),
        .i_rle_s_valid(w_zz_rle_m_valid),
        .i_rle_s_data (w_zz_rle_m_data),
        .i_rle_m_ready(w_fifo_s_ready),
        .o_rle_m_valid(w_rle_m_valid),
        .o_rle_m_data (w_rle_m_data)
    );

    sync_fifo #(
        .FIFO_WIDTH(9),
        .FIFO_DEPTH(64),
        .FIFO_LOG2_DEPTH(6)
    ) fifo_inst (
        .clk     (clk),
        .reset   (reset),
        .s_ready (w_fifo_s_ready),
        .s_valid (w_rle_m_valid),
        .s_data  (w_rle_m_data),
        .m_ready (w_dec_s_ready),
        .m_valid (w_fifo_m_valid),
        .m_data  (w_fifo_m_data),
        .m_done  (w_dec_s_done)
    );


/************************************************************************/
/*                                DECODER                               */
/************************************************************************/
//////////////////////////Decode Instance//////////////////////////
    decoder #(
        .IWIDTH(IWIDTH)
    ) decoder_inst (
        .i_dec_clk    (clk),
        .i_dec_reset  (reset),
        .o_dec_s_done (w_dec_s_done),
        .o_dec_s_ready(w_dec_s_ready),
        .i_dec_s_valid(w_fifo_m_valid),
        .i_dec_s_data (w_fifo_m_data),
        .o_dec_m_valid(w_dec_m_valid),
        .o_dec_m_data (w_dec_m_data)
    );

//////////////////////////Concat Instance//////////////////////////
    concat #(
        .IWIDTH(IWIDTH),
        .CONCAT_NUM(8)
    ) concat_inst (
        .i_cc_clk    (clk),
        .i_cc_reset  (reset),
        .i_cc_s_valid(w_dec_m_valid),
        .i_cc_s_data (w_dec_m_data),
        .o_cc_m_valid(w_cc_m_valid),
        .o_cc_m_data (w_cc_m_data)
    );

//////////////////////////Dequantizatoin Instance//////////////////////////
    dequantization #(
        .IWIDTH(IWIDTH),
        .OWIDTH(OWIDTH)
    ) dequant_inst (
        .i_dequant_clk    (clk),
        .i_dequant_reset  (reset),
        .i_dequant_s_valid(w_dequant_s_valid),
        .i_dequant_s_data (w_dequant_s_data),
        .o_dequant_m_valid(w_dequant_m_valid),
        .o_dequant_m_data (w_dequant_m_data)
    );

//////////////////////////1D IDCT Instance//////////////////////////
    idct #(
        .IWIDTH(OWIDTH),
        .OWIDTH(OWIDTH)
    ) idct_1d_inst (
        .i_idct_clk    (clk),
        .i_idct_reset  (reset),
        .i_idct_s_valid(w_dequant_m_valid),
        .i_idct_s_data (w_dequant_m_data),
        .o_idct_m_valid(w_1D_idct_m_valid),
        .o_idct_m_data (w_1D_idct_m_data)
    );

    idct_trunc #(
        .IWIDTH(OWIDTH),
        .OWIDTH(IWIDTH)
    ) idct_2d_inst (
        .i_idct_clk    (clk),
        .i_idct_reset  (reset),
        .i_idct_s_valid(w_2D_idct_s_valid),
        .i_idct_s_data (w_2D_idct_s_data),
        .o_idct_m_valid(w_2D_idct_m_valid),
        .o_idct_m_data (w_2D_idct_m_data)
    );

    // Output F/F
    always@(posedge clk) begin
        if(!reset)
            r_odata <= {8*IWIDTH{1'b0}};
        else if(w_2D_idct_m_valid)
            r_odata <= w_2D_idct_m_data;
        else
            r_odata <= r_odata;
    end

    assign o_isram_data = w_zz_isram_m_data;
    assign o_osram_data = r_odata;

endmodule