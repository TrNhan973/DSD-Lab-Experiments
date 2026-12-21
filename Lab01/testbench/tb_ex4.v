`timescale 1ns/1ps
module tb_ex4;
  reg [3:0] a, b; reg cin; integer i, j, k, err = 0;
  wire [3:0] s_g, s_d, s_b; wire c_g, c_d, c_b;
  four_bit_adder_STRU GL (cin, a, b, s_g, c_g);
  Four_bit_Adder_DF   DF (a, b, cin, s_d, c_d);
  assign s_b = s_d; assign c_b = c_d;   // no behavioral adder in the lab sheet
  wire [4:0] exp = a + b + cin;
  initial begin
    $dumpfile("sim/ex4.vcd"); $dumpvars(0, tb_ex4);
    $display("EX4  (selected vectors)  A    B   Cin | Sum Cout | GL DF");
    for (k = 0; k < 2; k = k + 1)
      for (i = 0; i < 16; i = i + 1)
        for (j = 0; j < 16; j = j + 1) begin
          a = i; b = j; cin = k; #5;
          if ({c_g,s_g}!==exp || {c_d,s_d}!==exp || {c_b,s_b}!==exp) err = err + 1;
          if ((i==0&&j==0) || (i==5&&j==3) || (i==9&&j==7) || (i==15&&j==1) || (i==15&&j==15))
            $display("EX4  %2d + %2d + %0d = %2d (S=%b Cout=%b) | %s %s", a,b,cin,exp,s_g,c_g,
              ({c_g,s_g}==exp)?"ok":"ERR", ({c_d,s_d}==exp)?"ok":"ERR");
        end
    $display("EX4 RESULT: %s (512 exhaustive vectors, %0d errors)", err==0?"PASS":"FAIL", err); $finish;
  end
endmodule
