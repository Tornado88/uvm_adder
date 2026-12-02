// =============================================================
// 【概念】Driver（uvm_driver，属于 uvm_component 一支）
//   从 sequencer 取 transaction，转成引脚上的时序。
//   握手：get_next_item() -> 驱动 -> item_done()
// =============================================================
class adder_driver extends uvm_driver #(adder_txn);

  `uvm_component_utils(adder_driver)

  virtual adder_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  // 【概念】config_db：取得 tb_top 放进来的 virtual interface
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual adder_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "driver 没有拿到 virtual interface，检查 tb_top 中的 uvm_config_db::set")
  endfunction

  // run_phase 是 task，消耗仿真时间
  virtual task run_phase(uvm_phase phase);
    // 复位期间通过 clocking block 输出空闲值，与 drive_one() 的驱动方式保持一致
    vif.drv_cb.valid <= 1'b0;
    vif.drv_cb.a     <= '0;
    vif.drv_cb.b     <= '0;
    @(posedge vif.rst_n);            // 等复位结束

    forever begin
      seq_item_port.get_next_item(req);   // 阻塞，直到 sequence 发来一笔
      `uvm_info("DRV", {"drive: ", req.convert2string()}, UVM_HIGH)
      drive_one(req);
      seq_item_port.item_done();          // 告诉 sequencer：这笔已完成
    end
  endtask

  // 产生一个周期的 valid 脉冲
  virtual task drive_one(adder_txn t);
    repeat (t.delay) @(vif.drv_cb);
    @(vif.drv_cb);
    vif.drv_cb.valid <= 1'b1;
    vif.drv_cb.a     <= t.a;
    vif.drv_cb.b     <= t.b;
    @(vif.drv_cb);
    vif.drv_cb.valid <= 1'b0;
  endtask

endclass
