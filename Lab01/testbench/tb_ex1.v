`timescale 1ns/1ps
module tb_ex1;
  reg a, b; integer i, err = 0;
  wire [6:0] df, bh, gl;   // {and,or,not,nand,nor,xor,xnor}
  allgate_DF DF (a,b,df[6],df[5],df[4],df[3],df[2],df[1],df[0]);
  allgate_BH BH (a,b,bh[6],bh[5],bh[4],bh[3],bh[2],bh[1],bh[0]);
  allgate_GL GL (a,b,gl[6],gl[5],gl[4],gl[3],gl[2],gl[1],gl[0]);
  initial begin
    $dumpfile("sim/ex1.vcd"); $dumpvars(0, tb_ex1);
    $display("EX1  a b | AND OR NOT NAND NOR XOR XNOR | DF BH GL");
    for (i = 0; i < 4; i = i + 1) begin
      {a,b} = i[1:0]; #10;
      $display("EX1  %b %b |  %b   %b   %b    %b    %b   %b    %b  | %s %s %s", a,b,df[6],df[5],df[4],df[3],df[2],df[1],df[0],
        (df=={a&b,a|b,~a,~(a&b),~(a|b),a^b,~(a^b)})?"ok":"ERR",
        (bh==df)?"ok":"ERR", (gl==df)?"ok":"ERR");
      if (df!=={a&b,a|b,~a,~(a&b),~(a|b),a^b,~(a^b)} || bh!==df || gl!==df) err = err + 1;
    end
    $display("EX1 RESULT: %s (%0d errors)", err==0?"PASS":"FAIL", err); $finish;
  end
endmodule
