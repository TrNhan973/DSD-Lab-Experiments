// Electronic die: the LFSR runs at 50 MHz; pressing KEY2 captures
// (rnd mod 6) + 1. The press time is random, so the value is too.
module lab2_die (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
                 output [17:0] LEDR, output [8:0] LEDG,
                 output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk = CLOCK_50, rst_n = KEY[3];
  wire [7:0] rnd;
  reg  [2:0] k;                       // 2-FF synchronizer + previous value
  reg  [2:0] face;
  wire press = k[1] & ~k[2];          // one-clock pulse on the press edge

  lfsr8 u_rnd (.clk(clk), .rst_n(rst_n), .en(1'b1), .load(1'b0), .seed(8'h01), .q(rnd));

  always @(posedge clk or negedge rst_n)
    if (!rst_n) k <= 3'b000;
    else        k <= {k[1:0], ~KEY[2]};          // KEY2 pressed -> 1

  always @(posedge clk or negedge rst_n)
    if (!rst_n)      face <= 3'd1;
    else if (press)  face <= (rnd % 8'd6) + 3'd1;  // 1..6

  assign LEDR = 18'b0;
  assign LEDG = {8'b0, ~KEY[2]};
  hex7seg h0 (.hex({1'b0, face}), .seg(HEX0));
  assign HEX1 = 7'h7F, HEX2 = 7'h7F, HEX3 = 7'h7F, HEX4 = 7'h7F,
         HEX5 = 7'h7F, HEX6 = 7'h7F, HEX7 = 7'h7F;
endmodule
