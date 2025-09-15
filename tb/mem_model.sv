module mem_model #(parameter AW=16)(
  input  logic        clk,
  input  logic        rd_req,
  input  logic [31:0] rd_addr,
  output logic        rd_ack,
  output logic [31:0] rd_data,
  input  logic        wr_req,
  input  logic [31:0] wr_addr,
  input  logic [31:0] wr_data,
  output logic        wr_ack
);
  logic [31:0] mem [0:(1<<AW)-1];

  // Simple 1-cycle latency model
  always_ff @(posedge clk) begin
    rd_ack  <= rd_req;
    wr_ack  <= wr_req;
    if (wr_req) mem[wr_addr[AW+1:2]] <= wr_data;
    rd_data <= mem[rd_addr[AW+1:2]];
  end

  // Expose for TB preload via hierarchical reference (Verilator friendly)
  // task preload(input int addr, input logic [31:0] data);
  //   mem[addr] = data;
  // endtask
endmodule
