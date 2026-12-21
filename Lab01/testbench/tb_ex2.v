`timescale 1ns/1ps
module tb_ex2;
  reg a, b; integer i, err = 0;
  wire s_df, c_df, s_bh, c_bh, s_gl, c_gl;
  half_adder_dataflow   DF (a,b,s_df,c_df);
  half_adder_behavior   BH (s_bh,c_bh,a,b);
  half_adder_structeral GL (a,b,s_gl,c_gl);
  initial begin
    $dumpfile("sim/ex2.vcd"); $dumpvars(0, tb_ex2);
    $display("EX2  a b | S Cout | DF BH GL");
    for (i = 0; i < 4; i = i + 1) begin
      {a,b} = i[1:0]; #10;
      $display("EX2  %b %b | %b  %b   | %s %s %s", a,b,s_df,c_df,
        ({c_df,s_df}==a+b)?"ok":"ERR", ({c_bh,s_bh}==a+b)?"ok":"ERR", ({c_gl,s_gl}==a+b)?"ok":"ERR");
      if ({c_df,s_df}!==a+b || {c_bh,s_bh}!==a+b || {c_gl,s_gl}!==a+b) err = err + 1;
    end
    $display("EX2 RESULT: %s (%0d errors)", err==0?"PASS":"FAIL", err); $finish;
  end
endmodule
