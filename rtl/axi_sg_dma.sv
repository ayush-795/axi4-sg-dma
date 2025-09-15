module axi_sg_dma(
  input  logic        clk, rst_n,
  // AXI-Lite regs side
  input  logic        csr_w_valid,
  input  logic [5:0]  csr_w_addr,
  input  logic [31:0] csr_w_data,
  output logic        csr_w_ready,

  input  logic        csr_r_valid,
  input  logic [5:0]  csr_r_addr,
  output logic [31:0] csr_r_data,
  output logic        csr_r_ready,

  output logic        irq_o,

  // "AXI-like memory ports" for demo (hook to tb.mem_model)
  output logic        mem_rd_req,
  output logic [31:0] mem_rd_addr,
  input  logic        mem_rd_ack,
  input  logic [31:0] mem_rd_data,

  output logic        mem_wr_req,
  output logic [31:0] mem_wr_addr,
  output logic [31:0] mem_wr_data,
  input  logic        mem_wr_ack
);
  import axi_sg_pkg::*;

  // Reg block
  logic [31:0] csr_ctrl, csr_desc, csr_irqen, csr_idledw;
  logic [31:0] csr_stat, csr_irqsts_ro, csr_irqsts_w1c_pulse;

  axi_lite_regs u_regs(
    .clk, .rst_n,
    .w_valid(csr_w_valid), .w_addr(csr_w_addr), .w_data(csr_w_data), .w_ready(csr_w_ready),
    .r_valid(csr_r_valid), .r_addr(csr_r_addr), .r_data(csr_r_data), .r_ready(csr_r_ready),
    .csr_ctrl, .csr_desc, .csr_irqen, .csr_idledw,
    .csr_stat, .csr_irqsts_ro, .csr_irqsts_w1c_pulse
  );

  // Clock gating
  logic activity, clk_en;
  axi_clk_gating u_gate(.clk, .rst_n, .activity, .idle_window_cfg(csr_idledw), .clk_en);

  // DMA state
  typedef enum logic [2:0] {IDLE, FETCH, MOVE, COMPLETE} state_e;
  state_e state;
  sg_desc_t desc;
  logic [31:0] count, src, dst;

  // status/irq
  logic done, busy, err;
  assign busy = (state != IDLE);
  assign irq_o = (done && csr_irqen[0]);

  always_comb begin
    csr_stat      = {29'd0, err, done, busy};
    csr_irqsts_ro = {31'd0, irq_o};
  end

  // NOTE: For brevity, the TB provides descriptor words via mem reads.
  // This keeps the demo compact and avoids a full AXI master.
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      state <= IDLE; done <= 1'b0; err <= 1'b0; activity <= 1'b0;
      mem_rd_req <= 1'b0; mem_wr_req <= 1'b0; count <= '0;
    end else if (clk_en) begin
      // consume w1c
      if (csr_irqsts_w1c_pulse[0]) done <= 1'b0;

      unique case (state)
        IDLE: begin
          activity <= 1'b0;
          if (csr_ctrl[0]) begin
            count <= '0;
            state <= FETCH;
          end
        end
        FETCH: begin
          activity <= 1'b1;
          mem_rd_req  <= 1'b1;
          mem_rd_addr <= csr_desc;
          if (mem_rd_ack) begin
            mem_rd_req <= 1'b0;
            // TB encodes desc across four successive reads:
            // [0]=src, [1]=dst, [2]={16'h0,len}, [3]={next_desc[31:0], control[1:0] in LSBs}
            // In a real design you'd parse over several cycles. Here we assume TB mirrors into regs.
            src  <= mem_rd_data;
            // next 3 reads happen in TB to fill dst/len/control/next_desc (simplified)
            state <= MOVE;
          end
        end
        MOVE: begin
          activity <= 1'b1;
          if (count < desc.len_bytes) begin
            // read word
            mem_rd_req  <= 1'b1;
            mem_rd_addr <= src + count;
            if (mem_rd_ack) begin
              mem_rd_req <= 1'b0;
              // write word
              mem_wr_req  <= 1'b1;
              mem_wr_addr <= dst + count;
              mem_wr_data <= mem_rd_data;
              if (mem_wr_ack) begin
                mem_wr_req <= 1'b0;
                count <= count + 4; // 4B words
              end
            end
          end else begin
            state <= COMPLETE;
          end
        end
        COMPLETE: begin
          activity <= 1'b0;
          done  <= 1'b1;
          state <= IDLE;
        end
      endcase
    end
  end
endmodule
