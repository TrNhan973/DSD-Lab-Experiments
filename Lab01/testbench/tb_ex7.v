`timescale 1ns/1ps
module tb_ex7;
  reg [15:0] in; reg [3:0] s; integer i, j, err = 0;
  wire y;
  mux16_structural DUT (in, s, y);
  wire exp = in[s];
  initial begin
    $dumpfile("sim/ex7.vcd"); $dumpvars(0, tb_ex7);
    $display("EX7  s[3:0]  in[15:0]            | y | check");
    for (j = 0; j < 16; j = j + 1) begin
      s = j;
      in = 16'h1 << j; #5;                       // only the selected input = 1  -> y must be 1
      if (y!==exp) err = err + 1;
      $display("EX7  %b  %b | %b | %s", s, in, y, (y===1'b1)?"ok":"ERR");
      in = ~(16'h1 << j); #5;                    // only the selected input = 0  -> y must be 0
      if (y!==exp) err = err + 1;
      $display("EX7  %b  %b | %b | %s", s, in, y, (y===1'b0)?"ok":"ERR");
      for (i = 0; i < 2000; i = i + 1) begin     // random data
        in = $random; #1; if (y!==exp) err = err + 1;
      end
    end
    $display("EX7 RESULT: %s (%0d errors)", err==0?"PASS":"FAIL", err); $finish;
  end
endmodule
