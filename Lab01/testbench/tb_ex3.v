`timescale 1ns/1ps
module tb_ex3;
  reg a, b, c; integer i, err = 0;
  wire s0,c0,s1,c1,s2,c2,s3,c3,s4,c4;
  full_adder_DF   U0 (a,b,c,s0,c0);
  full_adder_BH1  U1 (a,b,c,s1,c1);
  full_adder      U2 (a,b,c,s2,c2);
  full_adder_BH   U3 (a,b,c,s3,c3);
  full_adder_STRU U4 (a,b,c,s4,c4);
  wire [1:0] exp = a + b + c;
  initial begin
    $dumpfile("sim/ex3.vcd"); $dumpvars(0, tb_ex3);
    $display("EX3  A B Cin | S Cout | DF CASE IF BH GL");
    for (i = 0; i < 8; i = i + 1) begin
      {a,b,c} = i[2:0]; #10;
      $display("EX3  %b %b %b  | %b  %b   | %s %s %s %s %s", a,b,c,s0,c0,
        ({c0,s0}==exp)?"ok":"ERR", ({c1,s1}==exp)?"ok":"ERR", ({c2,s2}==exp)?"ok":"ERR",
        ({c3,s3}==exp)?"ok":"ERR", ({c4,s4}==exp)?"ok":"ERR");
      if ({c0,s0}!==exp || {c1,s1}!==exp || {c2,s2}!==exp || {c3,s3}!==exp || {c4,s4}!==exp) err = err + 1;
    end
    $display("EX3 RESULT: %s (%0d errors)", err==0?"PASS":"FAIL", err); $finish;
  end
endmodule
