// =============================================================
// 【概念】Sequencer
//   不需要自己写任何代码，直接用参数化的 uvm_sequencer 即可。
// =============================================================
typedef uvm_sequencer #(adder_txn) adder_sequencer;


// =============================================================
// 【概念】Agent（uvm_agent）
//   封装一种接口协议：sequencer + driver + monitor
//   ACTIVE ：三者都建，驱动 DUT
//   PASSIVE：只建 monitor，只观察（例如在系统级复用时）
// =============================================================
class adder_agent extends uvm_agent;

  `uvm_component_utils(adder_agent)

  adder_sequencer sqr;
  adder_driver    drv;
  adder_monitor   mon;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  // build_phase：自顶向下执行，在这里创建子组件
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // 【概念】config_db：由上层（test）决定这个 agent 是 active 还是 passive
    void'(uvm_config_db#(uvm_active_passive_enum)::get(this, "", "is_active", is_active));
    `uvm_info("AGT", $sformatf("is_active = %s", is_active.name()), UVM_LOW)

    // 【概念】Factory：用 type_id::create 创建组件
    mon = adder_monitor::type_id::create("mon", this);
    if (get_is_active() == UVM_ACTIVE) begin
      sqr = adder_sequencer::type_id::create("sqr", this);
      drv = adder_driver   ::type_id::create("drv", this);
    end
  endfunction

  // connect_phase：连接 TLM 端口
  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (get_is_active() == UVM_ACTIVE)
      drv.seq_item_port.connect(sqr.seq_item_export);
  endfunction

endclass
