# AXI4 Scatter–Gather DMA (Educational Demo) 🧪

Minimal, simulation-oriented SG-DMA in SystemVerilog with:
- AXI-Lite-style control block (simplified handshakes)
- Descriptor chaining & burst-like copies via a lightweight memory port
- Idle detection & clock-enable gating to reduce toggles (a proxy for dynamic power)
- Verilator test harness that dumps VCD + Python script to count toggles
- CI workflow (GitHub Actions) to build & run

⚠️ This is an **educational demo**, not production AXI IP. The "AXI-like" memory interface
in `axi_sg_dma` is simplified to keep the project weekend-sized and easy to follow.

## Quickstart
```bash
# Build & run simulation (generates wave.vcd)
make -C tb run

# Count toggles (rough metric)
python3 scripts/power_est.py wave.vcd
```

## Repo Structure
```
rtl/      # SystemVerilog RTL
tb/       # Testbench, Verilator C++ harness, Makefile
scripts/  # Utility scripts (power/toggle estimate)
docs/     # Spec, microarchitecture, verification notes
.github/  # CI workflow
```

## What this demonstrates
- Control/Status registers + descriptor head pointer
- Descriptor fetch/move/complete FSM
- Idle-window based clock-enable gating (reduces toggles during inactivity)
- CI automation and reproducibility

## License
MIT
