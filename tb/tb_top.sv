`timescale 1ns/1ps
// =============================================================
// 顶层 module：静态世界（module/interface）和动态世界（UVM class）的交界
//   1. 产生时钟和复位
//   2. 例化 interface 和 DUT
//   3. 把 virtual interface 放进 config_db
//   4. 调用 run_test() 启动 UVM
// =============================================================
module tb_top;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import adder_pkg::*;

  logic clk;

  adder_if intf (clk);

  adder dut (
    .clk       (clk),
    .rst_n     (intf.rst_n),
    .valid     (intf.valid),
    .a         (intf.a),
    .b         (intf.b),
    .out_valid (intf.out_valid),
    .sum       (intf.sum)
  );

  // 时钟：周期 10ns
  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end

  // 复位：低有效，保持 3 个周期
  //   在时钟下降沿释放复位，避开 posedge：
  //   若在 posedge 用阻塞赋值释放，DUT 的 always_ff 在同一时刻看到的
  //   rst_n 是 0 还是 1 取决于仿真器调度顺序（race）。
  initial begin
    intf.rst_n = 1'b0;
    repeat (3) @(posedge clk);
    @(negedge clk);
    intf.rst_n = 1'b1;
  end

  initial begin
    // 【概念】config_db + virtual interface
    //   路径 "uvm_test_top.env.agt.*" 表示 agent 下所有组件（driver、monitor）都能拿到
    uvm_config_db#(virtual adder_if)::set(null, "uvm_test_top.env.agt.*", "vif", intf);

    // 超时保护：平台卡死（例如 sequence 或 driver 阻塞）时自动结束仿真并报 FATAL
    //   第二个参数 1 表示允许命令行 +UVM_TIMEOUT 覆盖这个值
    uvm_top.set_timeout(1ms, 1);

    // 启动 UVM；命令行 +UVM_TESTNAME 会覆盖这里的默认值
    run_test("adder_base_test");
  end

  // 加 +WAVE 时导出波形
  initial begin
    if ($test$plusargs("WAVE")) begin
      $dumpfile("wave.vcd");
      $dumpvars(0, tb_top);
    end
  end

endmodule
