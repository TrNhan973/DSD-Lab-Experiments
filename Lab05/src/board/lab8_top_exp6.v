`timescale 1ns/1ps
// lab8_top_exp6: board top level of Experiment 6 (bne, ori)
//   the same lab8_top, but program 1 (SW[12] = 1) is test_ext.dat instead of fib.dat
//   compile it with the exp6/ versions of maindec, aludec, controller, datapath, mips + immext
module lab8_top_exp6 (input         CLOCK_50,
                      input  [3:0]  KEY,
                      input  [17:0] SW,
                      output [17:0] LEDR,
                      output [8:0]  LEDG,
                      output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  lab8_top #(.PROG0("memfile.dat"), .PROG1("test_ext.dat")) board
    (.CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR), .LEDG(LEDG),
     .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
     .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
