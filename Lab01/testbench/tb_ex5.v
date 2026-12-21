`timescale 1ns/1ps
module tb_ex5;
  reg i0, i1, sel; integer i, err = 0;
  wire y_df, y_bh, y_gl;
  mux21_data_flow  DF (i0,i1,sel,y_df);
  mux21_Behavioural BH (i0,i1,sel,y_bh);
  mux21_structural GL (i0,i1,sel,y_gl);
  wire exp = sel ? i1 : i0;
  initial begin
    $dumpfile("sim/ex5.vcd"); $dumpvars(0, tb_ex5);
    $display("EX5  sel i1 i0 | y | DF BH GL");
    for (i = 0; i < 8; i = i + 1) begin
      {sel,i1,i0} = i[2:0]; #10;
      $display("EX5   %b   %b  %b | %b | %s %s %s", sel,i1,i0,y_df,
        (y_df===exp)?"ok":"ERR",(y_bh===exp)?"ok":"ERR",(y_gl===exp)?"ok":"ERR");
      if (y_df!==exp || y_bh!==exp || y_gl!==exp) err = err + 1;
    end
    $display("EX5 RESULT: %s (%0d errors)", err==0?"PASS":"FAIL", err); $finish;
  end
endmodule
