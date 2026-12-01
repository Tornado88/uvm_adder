// =============================================================
// 【概念】Scoreboard（uvm_scoreboard）
//   收到 monitor 广播的 transaction，用参考模型算出期望值并比对。
//   这里的参考模型只有一行：exp = a + b
// =============================================================
class adder_scoreboard extends uvm_scoreboard;

  `uvm_component_utils(adder_scoreboard)

  // 【概念】TLM analysis imp：接收端，必须实现 write() 函数
  uvm_analysis_imp #(adder_txn, adder_scoreboard) imp;

  int unsigned n_pass;
  int unsigned n_fail;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    imp = new("imp", this);
  endfunction

  // monitor 调用 ap.write(t) 时，这个函数被自动调用
  virtual function void write(adder_txn t);
    bit [8:0] exp = t.a + t.b;     // 参考模型
    if (t.sum === exp) begin
      n_pass++;
    end else begin
      n_fail++;
      `uvm_error("SCB", $sformatf("MISMATCH: %s, expected sum=%0d", t.convert2string(), exp))
    end
  endfunction

  // check_phase：仿真结束后的检查
  virtual function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (n_pass + n_fail == 0)
      `uvm_error("SCB", "一笔事务都没检查到，验证平台可能有问题")
  endfunction

  // report_phase：打印总结
  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("SCB", $sformatf("checked %0d txns: %0d pass, %0d fail",
                               n_pass + n_fail, n_pass, n_fail), UVM_NONE)
  endfunction

endclass
