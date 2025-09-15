`timescale 1ns/1ps
module top_tb;
  logic clk=0, rst_n=0;
  always #5 clk = ~clk;

  // CSR wires
  logic csr_w_valid, csr_r_valid;
  logic [5:0] csr_w_addr, csr_r_addr;
  logic [31:0] csr_w_data, csr_r_data;
  logic csr_w_ready, csr_r_ready, irq;

  // MEM wires
  logic mem_rd_req, mem_wr_req, mem_rd_ack, mem_wr_ack;
  logic [31:0] mem_rd_addr, mem_wr_addr, mem_rd_data, mem_wr_data;

  axi_sg_dma dut(
    .clk(clk), .rst_n(rst_n),
    .csr_w_valid, .csr_w_addr, .csr_w_data, .csr_w_ready,
    .csr_r_valid, .csr_r_addr, .csr_r_data, .csr_r_ready,
    .irq_o(irq),
    .mem_rd_req, .mem_rd_addr, .mem_rd_ack, .mem_rd_data,
    .mem_wr_req, .mem_wr_addr, .mem_wr_data, .mem_wr_ack
  );

  mem_model u_mem(.clk(clk),
    .rd_req(mem_rd_req), .rd_addr(mem_rd_addr), .rd_ack(mem_rd_ack), .rd_data(mem_rd_data),
    .wr_req(mem_wr_req), .wr_addr(mem_wr_addr), .wr_data(mem_wr_data), .wr_ack(mem_wr_ack));

  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, top_tb);
    repeat(4) @(posedge clk);
    rst_n = 1;
  end
endmodule
