`timescale 1ns/1ps
module tb_ex6;
  reg [3:0] in; reg [1:0] s; integer i, j, err = 0;
  wire y_gl, y_df, y_b1, y_b2;
  mux41_strutural GL (in[0],in[1],in[2],in[3],s[0],s[1],y_gl);
  mux41_df        DF (in[0],in[1],in[2],in[3],s[0],s[1],y_df);
  mux41beh_v1     B1 (in, s, y_b1);
  mux41beh_v2     B2 (in, s, y_b2);
  wire exp = in[s];
  initial begin
    $dumpfile("sim/ex6.vcd"); $dumpvars(0, tb_ex6);
    $display("EX6  s1s0 in[3:0] | y | GL DF IF CASE   (one-hot data shown)");
    for (j = 0; j < 4; j = j + 1)
      for (i = 0; i < 16; i = i + 1) begin
        s = j; in = i; #5;
        if (y_gl!==exp || y_df!==exp || y_b1!==exp || y_b2!==exp) err = err + 1;
        if (i==1 || i==2 || i==4 || i==8)
          $display("EX6   %b   %b | %b | %s %s %s %s", s, in, y_gl,
            (y_gl===exp)?"ok":"ERR",(y_df===exp)?"ok":"ERR",(y_b1===exp)?"ok":"ERR",(y_b2===exp)?"ok":"ERR");
      end
    $display("EX6 RESULT: %s (64 exhaustive vectors, %0d errors)", err==0?"PASS":"FAIL", err); $finish;
  end
endmodule
