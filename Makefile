# 用法示例：
#   make vcs                                  # 默认跑 adder_base_test
#   make vcs TEST=adder_corner_test
#   make vcs VERB=UVM_HIGH                    # 打开 driver 的详细打印
#   make vcs DEFINES=+define+INJECT_BUG       # 注入 DUT bug
#   make vcs SEED=1234                        # 换随机种子
# 把 vcs 换成 xrun 或 questa 即可用其他仿真器

TEST    ?= adder_base_test
VERB    ?= UVM_MEDIUM
SEED    ?= 1
DEFINES ?=

PLUSARGS = +UVM_TESTNAME=$(TEST) +UVM_VERBOSITY=$(VERB)

# ---------------- Synopsys VCS ----------------
vcs:
	vcs -full64 -sverilog -ntb_opts uvm-1.2 $(DEFINES) -f filelist.f -l comp.log -o simv
	./simv $(PLUSARGS) +ntb_random_seed=$(SEED) -l sim_$(TEST).log

# ---------------- Cadence Xcelium ----------------
xrun:
	xrun -64bit -sv -uvm -uvmhome CDNS-1.2 $(DEFINES) -f filelist.f \
	     $(PLUSARGS) -svseed $(SEED) -l sim_$(TEST).log

# ---------------- Siemens Questa ----------------
questa:
	vlib work
	vlog -sv $(DEFINES) -f filelist.f -l comp.log
	vsim -c tb_top -sv_seed $(SEED) $(PLUSARGS) -do "run -all; quit -f" -l sim_$(TEST).log

clean:
	rm -rf simv* csrc *.log *.vcd *.key ucli.key vc_hdrs.h DVEfiles verdiLog \
	       xcelium.d xrun.history .simvision waves.shm work transcript *.wlf

.PHONY: vcs xrun questa clean
