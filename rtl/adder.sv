`timescale 1ns/1ps
// =============================================================
// DUT: 8 位加法器，输出打一拍（延迟 1 个时钟周期）
//   valid=1 时，a、b 有效；下一个时钟周期 out_valid=1，sum=a+b
//   编译时加 +define+INJECT_BUG 会注入一个"丢失进位"的 bug，
//   用来观察 scoreboard 怎样发现错误。
// =============================================================
module adder (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       valid,
  input  logic [7:0] a,
  input  logic [7:0] b,
  output logic       out_valid,
  output logic [8:0] sum
);

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      out_valid <= 1'b0;
      sum       <= '0;
    end else begin
      out_valid <= valid;
      if (valid) begin
`ifdef INJECT_BUG
        sum <= (a + b) & 9'h0FF;   // bug：最高位进位被丢掉
`else
        sum <= a + b;
`endif
      end
    end
  end

endmodule
