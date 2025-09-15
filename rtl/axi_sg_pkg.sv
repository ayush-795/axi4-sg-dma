package axi_sg_pkg;
  typedef struct packed {
    logic [31:0] src_addr;
    logic [31:0] dst_addr;
    logic [15:0] len_bytes;   // <= 4KB for demo
    logic [1:0]  control;     // bit0: irq_en, bit1: chain
    logic [31:0] next_desc;   // next descriptor pointer
  } sg_desc_t;

  // AXI-Lite regs (byte offsets)
  localparam int CSR_CTRL   = 'h00; // bit0: start, bit1: soft_reset
  localparam int CSR_STAT   = 'h04; // bit0: busy, bit1: done, bit2: err
  localparam int CSR_DESC   = 'h08; // head descriptor ptr
  localparam int CSR_IRQEN  = 'h0C; // irq enable
  localparam int CSR_IRQSTS = 'h10; // write-1-to-clear
  localparam int CSR_IDLEDW = 'h14; // idle threshold (cycles)
endpackage
