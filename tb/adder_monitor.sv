// =============================================================
// 【概念】Monitor（uvm_monitor）
//   只观察、不驱动：采样引脚，还原成 transaction，
//   通过 analysis port 广播出去（scoreboard 和 coverage 都会收到）。
// =============================================================
class adder_monitor extends uvm_monitor;

  `uvm_component_utils(adder_monitor)

  virtual adder_if vif;

  // 【概念】TLM analysis port：一对多广播，write() 不阻塞
  uvm_analysis_port #(adder_txn) ap;

  // DUT 有 1 拍延迟：先把输入存起来，等 out_valid 时再配对
  adder_txn in_q[$];

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db#(virtual adder_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "monitor 没有拿到 virtual interface")
  endfunction

  virtual task run_phase(uvm_phase phase);
    @(posedge vif.rst_n);
    forever begin
      @(vif.mon_cb);

      // 先处理输出：本拍的 out_valid 对应上一拍的输入
      if (vif.mon_cb.out_valid) begin
        adder_txn out_t;
        if (in_q.size() == 0) begin
          `uvm_error("MON", "out_valid=1 但没有对应的输入")
        end else begin
          out_t     = in_q.pop_front();
          out_t.sum = vif.mon_cb.sum;
          `uvm_info("MON", {"observed: ", out_t.convert2string()}, UVM_MEDIUM)
          ap.write(out_t);                 // 广播
        end
      end

      // 再处理输入
      if (vif.mon_cb.valid) begin
        adder_txn in_t = adder_txn::type_id::create("in_t");
        in_t.a = vif.mon_cb.a;
        in_t.b = vif.mon_cb.b;
        in_q.push_back(in_t);
      end
    end
  endtask

endclass
