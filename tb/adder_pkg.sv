`timescale 1ns/1ps
// =============================================================
// 把所有 class 放进一个 package，tb_top 中 import 即可
// include 的顺序很重要：被引用的类要先出现
// =============================================================
package adder_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "adder_txn.sv"
  `include "adder_seq.sv"
  `include "adder_driver.sv"
  `include "adder_monitor.sv"
  `include "adder_agent.sv"
  `include "adder_scoreboard.sv"
  `include "adder_coverage.sv"
  `include "adder_env.sv"
  `include "adder_test.sv"

endpackage
