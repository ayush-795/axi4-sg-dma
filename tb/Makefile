        VERILATOR ?= verilator
        TOP       := top_tb
        CPP       := sim_main.cpp

        all: run

        build:
		$(VERILATOR) -cc tb/$(TOP).sv rtl/axi_sg_pkg.sv rtl/axi_lite_regs.sv rtl/axi_clk_gating.sv rtl/axi_sg_dma.sv tb/mem_model.sv \		  --exe tb/$(CPP) --trace --timing --sv --top-module $(TOP) -Wno-fatal
		make -C obj_dir -f V$(TOP).mk

        run: build
		obj_dir/V$(TOP)

        clean:
		rm -rf obj_dir wave.vcd
