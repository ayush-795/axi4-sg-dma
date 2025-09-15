#include "Vtop_tb.h"
#include "verilated.h"
#include "verilated_vcd_c.h"

static void tick(Vtop_tb* top, VerilatedVcdC* tfp, vluint64_t &t) {
  top->clk = 0; top->eval(); tfp->dump(t++);
  top->clk = 1; top->eval(); tfp->dump(t++);
}

int main(int argc, char** argv) {
  Verilated::commandArgs(argc, argv);
  Verilated::traceEverOn(true);
  Vtop_tb* top = new Vtop_tb;
  VerilatedVcdC* tfp = new VerilatedVcdC;
  top->trace(tfp, 99);
  tfp->open("wave.vcd");

  vluint64_t t=0;
  // allow reset and initial blocks to run
  for (int i=0;i<40;i++) tick(top, tfp, t);

  // Program idle window (smaller = quicker gating)
  top->csr_w_valid = 1; top->csr_w_addr = 0x14; top->csr_w_data = 50; tick(top, tfp, t);
  top->csr_w_valid = 0; tick(top, tfp, t);

  // Start
  top->csr_w_valid = 1; top->csr_w_addr = 0x00; top->csr_w_data = 1; tick(top, tfp, t);
  top->csr_w_valid = 0;

  // Run for some cycles to exercise gating
  for (int i=0;i<5000;i++) tick(top, tfp, t);

  tfp->close();
  delete tfp; delete top;
  return 0;
}
