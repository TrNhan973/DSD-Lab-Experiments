// ============================================================================
//  DSD Lab 2 - Additional exercise 5 : PWM LED dimmer
//  An 8-bit counter runs on every CLOCK_50 edge (period 256 clocks,
//  50 MHz / 256 = 195 kHz). pwm = (cnt < duty): the LEDs are on for
//  duty/256 of every period, so brightness follows SW[7:0].
//  SW[7:0] = duty (HEX1-HEX0)   SW[17] = 1: second group uses ~duty
//  LEDR[7:0] = pwm   LEDR[15:8] = inverted dimmer (complementary duty)
//  HEX7..HEX4 = student ID
// ============================================================================
module pwm_gen #(parameter W = 8)
  (input clk, input rst_n, input [W-1:0] duty, output reg pwm);
  reg [W-1:0] cnt;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin cnt <= {W{1'b0}}; pwm <= 1'b0; end
    else begin
      cnt <= cnt + 1'b1;                 // free running, wraps every 2^W clocks
      pwm <= (cnt < duty);               // registered: no glitches on the LEDs
    end
endmodule

module lab2_bonus_pwm #(parameter [15:0] STUDENT_ID = 16'h1268)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk = CLOCK_50, rst_n = KEY[3];
  wire [7:0] duty = SW[7:0];
  wire p1, p2;

  pwm_gen #(8) u_p1 (.clk(clk), .rst_n(rst_n), .duty(duty),  .pwm(p1));
  pwm_gen #(8) u_p2 (.clk(clk), .rst_n(rst_n), .duty(~duty), .pwm(p2));

  assign LEDR = {2'b00, {8{SW[17] & p2}}, {8{p1}}};
  assign LEDG = {8'b0, p1};
  hex7seg h0 (.hex(duty[3:0]),          .seg(HEX0));
  hex7seg h1 (.hex(duty[7:4]),          .seg(HEX1));
  hex7seg h4 (.hex(STUDENT_ID[3:0]),    .seg(HEX4));
  hex7seg h5 (.hex(STUDENT_ID[7:4]),    .seg(HEX5));
  hex7seg h6 (.hex(STUDENT_ID[11:8]),   .seg(HEX6));
  hex7seg h7 (.hex(STUDENT_ID[15:12]),  .seg(HEX7));
  assign HEX2 = 7'h7F, HEX3 = 7'h7F;
endmodule
