// tb_lab8_top_exp6: board-level simulation of Experiment 6 (test_ext.dat on the DE2-115 top level)
`timescale 1ns/1ps
module tb_lab8_top_exp6;
  reg         CLOCK_50 = 0;
  reg  [3:0]  KEY = 4'b1111;
  reg  [17:0] SW = 0;
  wire [17:0] LEDR;
  wire [8:0]  LEDG;
  wire [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7;
  integer errors = 0, i;
  lab8_top_exp6 dut (.CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR), .LEDG(LEDG),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
  defparam dut.board.N_SLOW = 8;
  defparam dut.board.N_FAST = 2;
  always #10 CLOCK_50 = ~CLOCK_50;
  task press(input integer k); begin
    KEY[k] = 0; repeat (5) @(posedge CLOCK_50); KEY[k] = 1; repeat (5) @(posedge CLOCK_50);
  end endtask
  task check(input [31:0] exp); begin
    #1; if (dut.board.show !== exp) begin errors = errors + 1;
          $display("ERROR display = %h, expected %h", dut.board.show, exp); end
        else $display("ok    display = %h", exp);
  end endtask
  initial begin
    press(1); SW[17:16] = 2'b11;                           // memfile regression
    for (i = 0; i < 400 && !LEDG[0]; i = i + 1) @(posedge CLOCK_50);
    if (LEDG[0] !== 1'b1) begin errors = errors + 1; $display("ERROR no PASS LED"); end
    SW[17] = 0; SW[12] = 1; press(1); SW[17] = 1;          // test_ext
    for (i = 0; i < 400 && !LEDG[7]; i = i + 1) @(posedge CLOCK_50);
    SW[15:13] = 3'd5; SW[10:5] = 6'd21; check(32'h0000000F);
    SW[10:5] = 6'd22;                   check(32'h000080F1);
    $display("lab8_top_exp6: %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
