// =============================================================
// 【概念】Transaction（uvm_sequence_item，属于 uvm_object 一支）
//   一笔事务的抽象：一次加法 = (a, b) -> sum
//   rand 字段配合 constraint 做约束随机。
// =============================================================
class adder_txn extends uvm_sequence_item;

  rand bit [7:0]    a;
  rand bit [7:0]    b;
  rand int unsigned delay;   // 发送这笔事务之前空闲的周期数
  bit      [8:0]    sum;     // 不随机，由 monitor 从 DUT 输出端采样填入

  constraint c_delay { delay inside {[0:3]}; }

  // 【概念】Factory 注册：注册之后才能用 type_id::create() 创建，才能被 override
  `uvm_object_utils(adder_txn)

  function new(string name = "adder_txn");
    super.new(name);
  endfunction

  // 打印用。也可以用 `uvm_field_* 宏自动生成，这里手写，方便看清楚
  virtual function string convert2string();
    return $sformatf("a=%0d b=%0d sum=%0d delay=%0d", a, b, sum, delay);
  endfunction

endclass


// =============================================================
// 派生的 transaction：只产生边界值 0 和 255
//   adder_corner_test 用 factory override 把 adder_txn 整体替换成它，
//   sequence 的代码不用改一行。
// =============================================================
class adder_corner_txn extends adder_txn;

  constraint c_corner {
    a inside {8'h00, 8'hFF};
    b inside {8'h00, 8'hFF};
  }

  `uvm_object_utils(adder_corner_txn)

  function new(string name = "adder_corner_txn");
    super.new(name);
  endfunction

endclass
