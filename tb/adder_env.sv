// =============================================================
// 【概念】Env（uvm_env）
//   把 agent、scoreboard、coverage 组装起来，并连好 TLM 端口。
// =============================================================
class adder_env extends uvm_env;

  `uvm_component_utils(adder_env)

  adder_agent      agt;
  adder_scoreboard scb;
  adder_coverage   cov;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agt = adder_agent     ::type_id::create("agt", this);
    scb = adder_scoreboard::type_id::create("scb", this);
    cov = adder_coverage  ::type_id::create("cov", this);
  endfunction

  // 一个 analysis port 连到两个接收者：一对多广播
  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agt.mon.ap.connect(scb.imp);
    agt.mon.ap.connect(cov.analysis_export);
  endfunction

endclass
