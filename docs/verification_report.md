# Verification Report (Demo)

- Sanity test: start->fetch->move->complete, IRQ asserted when enabled.
- Idle gating: with `IDLEDW=50`, VCD toggle count drops compared to `clk_en` forced high.
- CI: Verilator build + run on push.

> Use `scripts/power_est.py wave.vcd` to print a rough toggle count.
