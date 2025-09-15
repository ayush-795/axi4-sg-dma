module axi_clk_gating(
  input  logic clk, rst_n,
  input  logic activity,               // asserted when engine is active
  input  logic [31:0] idle_window_cfg, // cycles to wait before gating
  output logic clk_en                  // use as if(clk_en) reg updates...
);
  logic [31:0] idle_cnt;
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      idle_cnt <= '0;
      clk_en   <= 1'b1;
    end else begin
      if (activity) begin
        idle_cnt <= '0;
        clk_en   <= 1'b1;
      end else if (idle_cnt < idle_window_cfg) begin
        idle_cnt <= idle_cnt + 1;
        clk_en   <= 1'b1;
      end else begin
        clk_en   <= 1'b0; // gate after idle window
      end
    end
  end
endmodule
