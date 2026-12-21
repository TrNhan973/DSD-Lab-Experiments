// Hours counter 00..23 (two BCD digits). It cannot be two independent
// bcd_counter stages: the ones digit wraps at 9 normally but at 3 when the
// tens digit is 2, so both digits are handled in one block.
module hours_counter (input clk, input rst_n, input clr, input en,
                      output reg [3:0] h1, output reg [3:0] h0, output co);
  wire last = (h1 == 4'd2) && (h0 == 4'd3);          // 23
  always @(posedge clk or negedge rst_n)
    if (!rst_n)          begin h1 <= 4'd0; h0 <= 4'd0; end
    else if (clr)        begin h1 <= 4'd0; h0 <= 4'd0; end
    else if (en) begin
      if (last)            begin h1 <= 4'd0;      h0 <= 4'd0; end   // 23 -> 00
      else if (h0 == 4'd9) begin h1 <= h1 + 4'd1; h0 <= 4'd0; end   // 09 -> 10, 19 -> 20
      else                       h0 <= h0 + 4'd1;
    end
  assign co = en && last;
endmodule

// HH:MM:SS clock on HEX5..HEX0 (HEX7-6 blank), same controls as lab2_ex4
module lab2_ex4_hms #(parameter integer CLK_HZ = 50_000_000)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk = CLOCK_50, rst_n = KEY[3], clr = ~KEY[0], run = SW[0];
  wire tick_1hz, tick_fast, tick;
  wire [3:0] s0, s1, m0, m1, h0, h1;
  wire c0, c1, c2, c3, c4;
  tick_gen #(.N(CLK_HZ))        t1 (.clk(clk), .rst_n(rst_n), .tick(tick_1hz));
  tick_gen #(.N(CLK_HZ / 1000)) t2 (.clk(clk), .rst_n(rst_n), .tick(tick_fast));
  assign tick = SW[17] ? tick_fast : tick_1hz;
  bcd_counter #(.MAX(4'd9)) u_s0 (.clk(clk), .rst_n(rst_n), .clr(clr), .en(tick & run), .q(s0), .co(c0));
  bcd_counter #(.MAX(4'd5)) u_s1 (.clk(clk), .rst_n(rst_n), .clr(clr), .en(c0), .q(s1), .co(c1));
  bcd_counter #(.MAX(4'd9)) u_m0 (.clk(clk), .rst_n(rst_n), .clr(clr), .en(c1), .q(m0), .co(c2));
  bcd_counter #(.MAX(4'd5)) u_m1 (.clk(clk), .rst_n(rst_n), .clr(clr), .en(c2), .q(m1), .co(c3));
  hours_counter             u_h  (.clk(clk), .rst_n(rst_n), .clr(clr), .en(c3), .h1(h1), .h0(h0), .co(c4));
  assign LEDR = {17'b0, run};
  assign LEDG = 9'b0;
  hex7seg x0 (.hex(s0), .seg(HEX0));
  hex7seg x1 (.hex(s1), .seg(HEX1));
  hex7seg x2 (.hex(m0), .seg(HEX2));
  hex7seg x3 (.hex(m1), .seg(HEX3));
  hex7seg x4 (.hex(h0), .seg(HEX4));
  hex7seg x5 (.hex(h1), .seg(HEX5));
  assign HEX6 = 7'h7F, HEX7 = 7'h7F;
endmodule
