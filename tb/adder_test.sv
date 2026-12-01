// =============================================================
// 【概念】Test（uvm_test）：最顶层组件
//   决定怎么配置 env、跑哪个 sequence。
//   运行时用 +UVM_TESTNAME=xxx 选择跑哪个 test，不用重新编译。
// =============================================================
class adder_base_test extends uvm_test;

  `uvm_component_utils(adder_base_test)

  adder_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    // 【概念】config_db：从上往下传配置。路径相对于 this（uvm_test_top）
    uvm_config_db#(uvm_active_passive_enum)::set(this, "env.agt", "is_active", UVM_ACTIVE);
    env = adder_env::type_id::create("env", this);
  endfunction

  // 打印组件树，对照 README 中的结构图看
  virtual function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction

  virtual task run_phase(uvm_phase phase);
    adder_rand_seq seq;

    // 【概念】Objection：举手表示"我还没做完，别结束 run_phase"
    phase.raise_objection(this);

    seq = adder_rand_seq::type_id::create("seq");
    if (!seq.randomize())
      `uvm_fatal("TEST", "sequence randomize failed")
    seq.start(env.agt.sqr);       // 在 sequencer 上启动 sequence，阻塞到 body() 结束

    #100ns;                       // 等最后一笔结果从 DUT 出来、被 monitor 采到

    // 放下手；所有 objection 都放下后 run_phase 结束
    phase.drop_objection(this);
  endtask

  // 根据错误数量打印最终结论
  virtual function void report_phase(uvm_phase phase);
    uvm_report_server svr;
    super.report_phase(phase);
    svr = uvm_report_server::get_server();
    if (svr.get_severity_count(UVM_ERROR) + svr.get_severity_count(UVM_FATAL) > 0)
      `uvm_info("TEST", "******** TEST FAILED ********", UVM_NONE)
    else
      `uvm_info("TEST", "******** TEST PASSED ********", UVM_NONE)
  endfunction

endclass


// =============================================================
// 【概念】Factory override
//   派生自 base_test，只多一行：把所有 adder_txn 替换成 adder_corner_txn。
//   sequence、driver、env 一行都不改，激励就变成了只有边界值。
// =============================================================
class adder_corner_test extends adder_base_test;

  `uvm_component_utils(adder_corner_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    // 要在相关对象被创建之前设置 override
    set_type_override_by_type(adder_txn::get_type(), adder_corner_txn::get_type());
    super.build_phase(phase);
  endfunction

endclass
