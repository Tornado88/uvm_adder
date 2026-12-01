# 最简 UVM 学习工程：8 位加法器验证

## 1. 目录结构

```
uvm_adder/
├── rtl/adder.sv            DUT：8 位加法器，输出延迟 1 拍
├── tb/
│   ├── adder_if.sv         interface + clocking block
│   ├── adder_txn.sv        transaction（含用于 override 的 corner_txn）
│   ├── adder_seq.sv        sequence
│   ├── adder_driver.sv     driver
│   ├── adder_monitor.sv    monitor
│   ├── adder_agent.sv      sequencer（typedef）+ agent
│   ├── adder_scoreboard.sv scoreboard
│   ├── adder_coverage.sv   功能覆盖率
│   ├── adder_env.sv        env
│   ├── adder_test.sv       base_test + corner_test
│   ├── adder_pkg.sv        package，include 所有 class
│   └── tb_top.sv           顶层 module
├── filelist.f
└── Makefile
```

## 2. 验证平台结构

```
tb_top (module)
 ├── clk / rst_n 产生
 ├── adder_if  intf ───────────────┐ (virtual interface 经 config_db 传入)
 ├── adder     dut                 │
 └── run_test()                    │
      └── uvm_test_top : adder_base_test / adder_corner_test
           └── env : adder_env     │
                ├── agt : adder_agent (ACTIVE)
                │    ├── sqr : adder_sequencer  ◄── seq.start(sqr)
                │    ├── drv : adder_driver  ───┤ 驱动 intf
                │    └── mon : adder_monitor ───┘ 采样 intf
                │          └── ap (analysis port)
                │                 ├──► scb.imp            : adder_scoreboard
                │                 └──► cov.analysis_export : adder_coverage
```

数据流：`sequence → sequencer → driver → 引脚 → DUT → 引脚 → monitor → scoreboard / coverage`

## 3. 概念与代码对照表

| 概念 | 文件 | 看哪里 |
|---|---|---|
| uvm_object vs uvm_component | `adder_txn.sv` / `adder_driver.sv` | `uvm_object_utils` 与 `uvm_component_utils` 的区别；component 的 `new` 多一个 `parent` 参数 |
| Transaction、rand、constraint | `adder_txn.sv` | `rand` 字段、`c_delay` |
| Sequence、inline constraint | `adder_seq.sv` | `body()`、`start_item` / `finish_item`、`randomize() with` |
| Sequencer | `adder_agent.sv` | 一行 `typedef` |
| Driver 握手 | `adder_driver.sv` | `get_next_item` → `drive_one` → `item_done` |
| Monitor | `adder_monitor.sv` | 输入队列 + 输出配对 |
| Agent（active/passive） | `adder_agent.sv` | `get_is_active()` 决定是否创建 drv/sqr |
| Env | `adder_env.sv` | 组装 + `connect_phase` |
| Test | `adder_test.sv` | `run_phase` 中启动 sequence |
| Phase | 所有组件 | `build`（自顶向下创建）→ `connect` → `end_of_elaboration`（打印拓扑）→ `run`（task）→ `check` → `report` |
| Objection | `adder_test.sv` | `raise_objection` / `drop_objection` |
| TLM analysis port / imp | `adder_monitor.sv`、`adder_scoreboard.sv`、`adder_env.sv` | `ap.write()` 一对多广播；scoreboard 实现 `write()` |
| uvm_subscriber + covergroup | `adder_coverage.sv` | `write()` 中 `cg.sample()` |
| Factory 创建 | 到处都是 | `xxx::type_id::create()` |
| Factory override | `adder_test.sv` | `adder_corner_test` 中的 `set_type_override_by_type` |
| config_db | `tb_top.sv`、`adder_test.sv`、`adder_driver.sv` | 传 virtual interface；传 `is_active` |
| Virtual interface / clocking block | `adder_if.sv` | `drv_cb`、`mon_cb` |
| Report 宏与 verbosity | 到处都是 | `uvm_info` 的 `UVM_HIGH` / `UVM_MEDIUM` / `UVM_NONE` |

## 4. 运行

需要商用仿真器（VCS、Xcelium、Questa 任选其一）：

```bash
make vcs                                # 或 make xrun / make questa
make vcs TEST=adder_corner_test
make vcs VERB=UVM_HIGH                  # 显示 driver 打印
make vcs SEED=42                        # 换随机种子
make vcs DEFINES=+define+INJECT_BUG     # 注入 bug
```

没有本地工具：可以在 EDA Playground（edaplayground.com）上运行。左侧选择 UVM 1.2、仿真器选 Synopsys VCS 或 Cadence Xcelium，把 `tb/` 下的文件和 `rtl/adder.sv` 都加进去，`testbench.sv` 的内容用 `tb_top.sv` 的内容，`design.sv` 的内容用 `adder.sv` 的内容。Run options 中加 `+UVM_TESTNAME=adder_base_test`。

正常结束时日志末尾应能看到：

```
UVM_INFO ... [SCB] checked N txns: N pass, 0 fail
UVM_INFO ... [COV] functional coverage = xx.xx%
UVM_INFO ... [TEST] ******** TEST PASSED ********
```

## 5. 建议做的实验（按顺序）

每个实验对应一个概念，改一处、跑一次、看现象：

1. **组件树**：看日志中 `print_topology` 打印的树，对照第 2 节的图。
2. **Verbosity**：分别用 `VERB=UVM_LOW`、`UVM_MEDIUM`、`UVM_HIGH` 跑，看哪些打印出现或消失。
3. **Scoreboard 抓 bug**：`DEFINES=+define+INJECT_BUG`，观察 `MISMATCH` 报错，以及哪些 a、b 组合会触发。
4. **Factory override**：跑 `TEST=adder_corner_test`，看 monitor 打印的 a、b 是否只有 0 和 255；对比两个 test 的覆盖率。
5. **Objection**：把 `adder_test.sv` 中的 `raise_objection` / `drop_objection` 注释掉，观察仿真在 0 时刻就结束，scoreboard 在 check_phase 报"一笔事务都没检查到"。
6. **Drain 时间**：把 `#100ns` 删掉，观察最后一笔是否漏检。
7. **config_db 路径**：把 `tb_top.sv` 中的路径改错（例如 `uvm_test_top.env.agent.*`），观察 driver 的 `NOVIF` fatal。
8. **Passive agent**：把 test 中的 `UVM_ACTIVE` 改为 `UVM_PASSIVE`，观察组件树中 drv、sqr 消失；此时 `seq.start(env.agt.sqr)` 会因句柄为 null 报错——想一想 test 应该怎样处理。
9. **提高覆盖率**：随机 test 中 `a=0`、`a=255` 这类 bin 很难随机命中。试着在 `adder_txn` 中加 `dist` 约束提高边界值的权重，再看覆盖率变化。

## 6. 这个工程没有覆盖的内容

以下概念可以在掌握本工程之后再学，结构上都是在这个工程基础上加东西：

- RAL 寄存器模型（`uvm_reg`）：需要一个带寄存器的 DUT
- Virtual sequence / virtual sequencer：需要两个以上 agent
- Callback
- `uvm_tlm_analysis_fifo`
- `uvm_field_*` 宏（本工程手写了 `convert2string`）
