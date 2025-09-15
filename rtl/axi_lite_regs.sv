module axi_lite_regs #(
  parameter AW = 6,  // 64B space
  parameter DW = 32
)(
  input  logic          clk, rst_n,
  // write
  input  logic          w_valid,
  input  logic [AW-1:0] w_addr,
  input  logic [DW-1:0] w_data,
  output logic          w_ready,
  // read
  input  logic          r_valid,
  input  logic [AW-1:0] r_addr,
  output logic [DW-1:0] r_data,
  output logic          r_ready,
  // out: registers
  output logic [31:0]   csr_ctrl,
  output logic [31:0]   csr_desc,
  output logic [31:0]   csr_irqen,
  output logic [31:0]   csr_idledw,
  input  logic [31:0]   csr_stat,
  input  logic [31:0]   csr_irqsts_ro, // hw-populated; sw write-1-to-clear handled here
  output logic [31:0]   csr_irqsts_w1c_pulse
);
  import axi_sg_pkg::*;
  // simple ready-high, single-cycle handshake model (ok for sim demo)
  assign w_ready = 1'b1;
  assign r_ready = 1'b1;

  logic [31:0] irqsts;
  assign csr_irqsts_w1c_pulse = irqsts; // pulse per write

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      csr_ctrl   <= '0;
      csr_desc   <= '0;
      csr_irqen  <= '0;
      csr_idledw <= 32'd1000; // default idle window
      irqsts     <= '0;
    end else begin
      irqsts <= '0;
      if (w_valid) begin
        unique case (w_addr)
          CSR_CTRL:   csr_ctrl   <= w_data;
          CSR_DESC:   csr_desc   <= w_data;
          CSR_IRQEN:  csr_irqen  <= w_data;
          CSR_IRQSTS: irqsts     <= w_data; // w1c pulse
          CSR_IDLEDW: csr_idledw <= w_data;
          default: ;
        endcase
      end
    end
  end

  always_comb begin
    unique case (r_addr)
      CSR_CTRL:    r_data = csr_ctrl;
      CSR_STAT:    r_data = csr_stat;
      CSR_DESC:    r_data = csr_desc;
      CSR_IRQEN:   r_data = csr_irqen;
      CSR_IRQSTS:  r_data = csr_irqsts_ro;
      CSR_IDLEDW:  r_data = csr_idledw;
      default:     r_data = '0;
    endcase
  end
endmodule
