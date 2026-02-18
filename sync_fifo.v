module sync_fifo
# (
   parameter   FIFO_WIDTH      = 9,
   parameter   FIFO_DEPTH      = 64,
   parameter   FIFO_LOG2_DEPTH = 6
)
(
   input                       clk,
   input                       reset,

   input                       s_valid,  //  input module -> FIFO
   output                      s_ready,  //  FIFO -> input module (FIFO가 데이터를 받을 준비가 되었는지)
   input   [FIFO_WIDTH-1:0]    s_data,   //  input module -> FIFO 

   input                       m_done,
   output                      m_valid,  //  FIFO -> output module
   input                       m_ready,  //  output module -> FIFO (FIFO가 보낸 데이터를 받을 준비가 되었는지)
   output  [FIFO_WIDTH-1:0]    m_data    //  FIFO -> output module
);

   wire                        w_s_valid;
   wire                        w_s_ready;
   wire    [FIFO_WIDTH-1:0]    w_s_data;

   wire                        w_m_valid;
   wire                        w_m_ready;
   wire    [FIFO_WIDTH-1:0]    w_m_data;


   wire o_empty;
   wire o_full;

   wire i_hs = w_s_valid & w_s_ready;  // input handshake
   wire o_hs = w_m_valid & w_m_ready;  // output handshake

   /// Wire / Reg 
   reg     [FIFO_LOG2_DEPTH-1:0]    wptr, wptr_nxt;
   reg                              wptr_round, wptr_round_nxt;
   reg     [FIFO_LOG2_DEPTH-1:0]    rptr, rptr_nxt;
   reg                              rptr_round, rptr_round_nxt;
   reg     [FIFO_WIDTH-1:0]         cmd_fifo [FIFO_DEPTH-1:0];

   /// Body
   integer i;
   always @(posedge clk ) begin
        if (!reset) begin
            for (i=0; i<FIFO_DEPTH; i=i+1)
                cmd_fifo[i] <= {(FIFO_WIDTH){1'b0}};
        end else if(m_done) begin
            for (i=0; i<FIFO_DEPTH; i=i+1)
                cmd_fifo[i] <= {(FIFO_WIDTH){1'b0}};
        end else if (i_hs) begin
            cmd_fifo[wptr] <= w_s_data;
        end
    end

    always @(posedge clk) begin
        if (!reset) begin
            wptr <= 0;
            wptr_round <= 0;
        end else if(m_done) begin
            wptr <= 0;
            wptr_round <= 0;
        end else if (i_hs) begin
            {wptr_round,wptr} <= {wptr_round_nxt,wptr_nxt};
        end
    end

   always @(*) begin
        if (wptr == (FIFO_DEPTH-1)) begin
            wptr_nxt = 0;
            wptr_round_nxt = ~wptr_round;
        end else begin
            wptr_nxt = wptr + 'd1;
            wptr_round_nxt = wptr_round;
        end
    end

   always @(posedge clk) begin
        if (!reset) begin
            rptr <= 0;
            rptr_round <= 0;
        end else if(m_done) begin
            rptr <= 0;
            rptr_round <= 0;
        end else if (o_hs) begin
            {rptr_round,rptr} <= {rptr_round_nxt,rptr_nxt};
        end
    end

   assign w_m_data = cmd_fifo[rptr];

   always @(*) begin
        if (rptr == (FIFO_DEPTH-1)) begin
            rptr_nxt = 0;
            rptr_round_nxt = ~rptr_round;
        end else begin
            rptr_nxt = rptr + 'd1;
            rptr_round_nxt = rptr_round;
        end
    end

   assign o_empty  = (wptr_round==rptr_round) && (wptr==rptr);
   assign o_full   = (wptr_round!=rptr_round) && (wptr==rptr);

   assign w_s_ready = ~o_full;
   assign w_m_valid = ~o_empty;

   assign w_s_valid = s_valid;
   assign s_ready   = w_s_ready;
   assign w_s_data  = s_data;

   assign m_valid   = w_m_valid;
   assign w_m_ready = m_ready;
   assign m_data    = w_m_data;

endmodule