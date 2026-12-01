`timescale 1ns/1ps
// =============================================================
// Interface：把 DUT 的引脚打包在一起
//   class 不能直接访问 module 里的信号，要通过 virtual interface
//   （virtual adder_if）访问，virtual interface 句柄通过
//   uvm_config_db 从 tb_top 传给 driver 和 monitor。
//
// clocking block：规定在时钟沿的什么时刻采样或驱动信号，
//   避免 testbench 和 DUT 之间的竞争（race）。
// =============================================================
interface adder_if (input logic clk);

  logic       rst_n;
  logic       valid;
  logic [7:0] a;
  logic [7:0] b;
  logic       out_valid;
  logic [8:0] sum;

  // driver 使用：在时钟沿之后 #1 驱动输出
  clocking drv_cb @(posedge clk);
    default input #1step output #1;
    output valid, a, b;
  endclocking

  // monitor 使用：在时钟沿之前（#1step）采样，只读
  clocking mon_cb @(posedge clk);
    default input #1step;
    input valid, a, b, out_valid, sum;
  endclocking

endinterface
