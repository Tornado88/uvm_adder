// =============================================================
// 【概念】功能覆盖率收集器（uvm_subscriber）
//   uvm_subscriber 自带一个 analysis_export，并要求实现 write()。
//   用来回答"我测到了哪些情况、还漏了哪些情况"。
// =============================================================
class adder_coverage extends uvm_subscriber #(adder_txn);

  `uvm_component_utils(adder_coverage)

  adder_txn t;

  covergroup cg;
    cp_a: coverpoint t.a {
      bins zero = {0};
      bins low  = {[1:127]};
      bins high = {[128:254]};
      bins max  = {255};
    }
    cp_b: coverpoint t.b {
      bins zero = {0};
      bins low  = {[1:127]};
      bins high = {[128:254]};
      bins max  = {255};
    }
    cp_carry: coverpoint t.sum[8] {
      bins no_carry = {0};
      bins carry    = {1};
    }
    cx_ab: cross cp_a, cp_b;      // a、b 区间的 4x4 = 16 种组合
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    cg = new();                   // 类中的 covergroup 必须在 new() 中创建
  endfunction

  virtual function void write(adder_txn t);
    this.t = t;
    cg.sample();
  endfunction

  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("COV", $sformatf("functional coverage = %0.2f%%", cg.get_coverage()), UVM_NONE)
  endfunction

endclass
