`timescale 1ns/1ps
module tb_tables;
  reg [17:0] SW = 0; reg [3:0] KEY = 4'hF; reg clk = 0;
  integer err = 0;
  lab4_e2_top e2 (.CLOCK_50(clk), .KEY(KEY), .SW(SW), .LEDR(), .LEDG(), .HEX0(),.HEX1(),.HEX2(),.HEX3(),.HEX4(),.HEX5(),.HEX6(),.HEX7());
  lab4_e4_top e4 (.CLOCK_50(clk), .KEY(KEY), .SW(SW), .LEDR(), .LEDG(), .HEX0(),.HEX1(),.HEX2(),.HEX3(),.HEX4(),.HEX5(),.HEX6(),.HEX7());
  lab4_e6_top e6 (.CLOCK_50(clk), .KEY(KEY), .SW(SW), .LEDR(), .LEDG(), .HEX0(),.HEX1(),.HEX2(),.HEX3(),.HEX4(),.HEX5(),.HEX6(),.HEX7());
  lab4_e8_top e8 (.CLOCK_50(clk), .KEY(KEY), .SW(SW), .LEDR(), .LEDG(), .HEX0(),.HEX1(),.HEX2(),.HEX3(),.HEX4(),.HEX5(),.HEX6(),.HEX7());
  task c(input [8*10-1:0] n, input [31:0] g, e); begin if (g!==e) begin err=err+1; $display("ERR %0s SW=%h got %h exp %h",n,SW,g,e); end end endtask
  task t2(input [7:0] a,b, input [15:0] lo,hi); begin SW={2'b00,a,b}; #1 c("E2 lo",e2.show,{a,b,lo}); SW[17]=1; #1 c("E2 hi",e2.show,{a,b,hi}); end endtask
  task t6(input [15:0] i, input [31:0] y0,y1); begin SW={2'b00,i}; #1 c("E6 s0",e6.y,y0); SW[17]=1; #1 c("E6 s1",e6.y,y1); end endtask
  task t8(input [2:0] op, input [6:0] a,b, input [31:0] r, input z); begin SW={op,1'b0,a,b}; #1 c("E8 res",e8.result,r); c("E8 zero",e8.zero,z); end endtask
  task t4(input [5:0] w, input [31:0] e); begin SW={12'b0,w}; #1 c("E4",e4.instr,e); end endtask
  initial begin
    t2(5,7,16'h000C,0); t2(127,1,16'h0080,0); t2(8'hFF,1,0,0); t2(8'h80,8'hFF,16'hFF7F,16'hFFFF);
    t2(100,100,16'h00C8,0); t2(8'hCE,8'h14,16'hFFE2,16'hFFFF);
    t4(0,32'h20080020); t4(1,32'h20090037); t4(2,32'h01098024); t4(4,32'hAC100004); t4(8,32'h12320009);
    t4(10,32'h32320048); t4(14,32'h0251A02A); t4(17,32'h0800000E); t4(31,32'h0800001F); t4(40,0);
    t6(16'h0005,32'h5,32'h14); t6(16'h0044,32'h44,32'h110); t6(16'h7FFF,32'h7FFF,32'h1FFFC);
    t6(16'h8000,32'hFFFF8000,32'hFFFE0000); t6(16'hFFF7,32'hFFFFFFF7,32'hFFFFFFDC); t6(16'h0009,9,32'h24);
    t8(3'b010,8,2,32'hA,0); t8(3'b110,8,2,6,0); t8(3'b000,8,2,0,1); t8(3'b001,8,2,32'hA,0);
    t8(3'b111,8,2,0,1); t8(3'b111,2,8,1,0); t8(3'b110,8,8,0,1); t8(3'b111,7'b1111011,3,1,0);
    t8(3'b111,3,7'b1111011,0,1); t8(3'b010,63,63,32'h7E,0); t8(3'b110,7'b1000000,63,32'hFFFFFF81,0);
    $display("tables (E2 T5, E4 T9, E6 T13, E8 T16): %0d errors -> %s", err, err?"FAIL":"PASS"); $finish;
  end
endmodule
