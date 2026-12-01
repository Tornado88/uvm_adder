// =============================================================
// 【概念】Sequence（uvm_sequence，属于 uvm_object 一支）
//   激励的"剧本"，写在 body() 里。
//   sequence 只决定"发什么"，"怎么驱动到引脚"由 driver 负责。
// =============================================================
class adder_rand_seq extends uvm_sequence #(adder_txn);

  `uvm_object_utils(adder_rand_seq)

  rand int unsigned num_txn;
  constraint c_num { num_txn inside {[20:40]}; }

  function new(string name = "adder_rand_seq");
    super.new(name);
  endfunction

  virtual task body();
    adder_txn t;

    `uvm_info(get_type_name(), $sformatf("sequence start, will send %0d txns", num_txn + 1), UVM_MEDIUM)

    // ---- 第 1 笔：定向激励，用 inline constraint（randomize() with）----
    t = adder_txn::type_id::create("t");
    start_item(t);                                   // 1. 向 sequencer 申请发送
    if (!t.randomize() with { a == 8'd255; b == 8'd1; })
      `uvm_error(get_type_name(), "randomize failed")
    finish_item(t);                                  // 2. 交给 driver，等待 item_done

    // ---- 后面：完全随机 ----
    repeat (num_txn) begin
      // 注意：用 type_id::create() 而不是 new()，factory override 才会生效
      t = adder_txn::type_id::create("t");
      start_item(t);
      if (!t.randomize())
        `uvm_error(get_type_name(), "randomize failed")
      finish_item(t);
    end

    `uvm_info(get_type_name(), "sequence done", UVM_MEDIUM)
  endtask

endclass
