// ============================================================================
// DSD Lab 3 - self-checking testbench for Experiments 1 - 5
// Run (Icarus Verilog):
//   iverilog -g2012 -o sim tb_lab3.v lab3_common.v key_pulse.v \
//            lab3_ex1.v lab3_ex2.v lab3_ex3.v lab3_ex4.v lab3_ex5.v
//   vvp sim
// Prints PASS/FAIL for every check and a summary. Writes tb_lab3.vcd.
// Small CLK_HZ values make the ticks fast enough to simulate.
// ============================================================================
`timescale 1ns/1ps
module tb_lab3;
  reg clk = 0;
  always #10 clk = ~clk;               // 50 MHz

  integer errors = 0, checks = 0;
  task check(input cond, input [8*64-1:0] msg);
    begin
      checks = checks + 1;
      if (cond) $display("  PASS  %0s", msg);
      else begin errors = errors + 1; $display("  FAIL  %0s", msg); end
    end
  endtask

  // ---------------- shared stimulus ----------------
  reg [3:0]  KEY = 4'b1111;
  reg [17:0] SW  = 18'd0;

  task press(input integer k, input integer hold);   // active-low key press
    begin
      @(negedge clk) KEY[k] = 1'b0;
      repeat (hold) @(negedge clk);
      KEY[k] = 1'b1;
      repeat (6) @(negedge clk);
    end
  endtask

  task do_reset;
    begin
      KEY = 4'b0111; repeat (3) @(negedge clk);
      KEY = 4'b1111; repeat (3) @(negedge clk);
    end
  endtask

  // ---------------- DUTs ----------------
  wire [17:0] r1, r2, r3, r4, r5;
  wire [8:0]  g1, g2, g3, g4, g5;
  wire [6:0]  h1[0:7], h2[0:7], h3[0:7], h4[0:7], h5[0:7];

  lab3_ex1 dut1 (clk, KEY, SW, r1, g1, h1[0], h1[1], h1[2], h1[3], h1[4], h1[5], h1[6], h1[7]);
  lab3_ex2 dut2 (clk, KEY, SW, r2, g2, h2[0], h2[1], h2[2], h2[3], h2[4], h2[5], h2[6], h2[7]);
  lab3_ex3 #(.CLK_HZ(40)) dut3 (clk, KEY, SW, r3, g3, h3[0], h3[1], h3[2], h3[3], h3[4], h3[5], h3[6], h3[7]);
  lab3_ex4 #(.CLK_HZ(64)) dut4 (clk, KEY, SW, r4, g4, h4[0], h4[1], h4[2], h4[3], h4[4], h4[5], h4[6], h4[7]);
  lab3_ex5 #(.CLK_HZ(16)) dut5 (clk, KEY, SW, r5, g5, h5[0], h5[1], h5[2], h5[3], h5[4], h5[5], h5[6], h5[7]);

  // count key_pulse pulses of Ex1 and their width
  integer npulse = 0, maxw = 0, w = 0;
  always @(posedge clk) begin
    if (dut1.p_count) begin npulse = npulse + 1; w = w + 1; if (w > maxw) maxw = w; end
    else w = 0;
  end

  // Ex2 expected table (bit, Mealy z before, Moore st after, Moore z after, Mealy st after)
  reg [0:10] bits    = 11'b1011011101_1;
  reg [0:10] mealy_z = 11'b0001001000_1;
  reg [2:0]  moore_s [0:10];
  reg [1:0]  mealy_s [0:10];
  integer i, ok;

  // Ex3 phase-duration measurement (in ticks)
  integer dur [0:5];
  reg [2:0] prev_st;

  function onehot3(input [2:0] v);
    onehot3 = (v == 3'b001) || (v == 3'b010) || (v == 3'b100);
  endfunction

  // Ex4 helpers
  function [6:0] ch(input integer k);  // character k on display (0 = HEX0)
    ch = dut4.d[k*7 +: 7];
  endfunction

  initial begin
    $dumpfile("tb_lab3.vcd");
    $dumpvars(0, tb_lab3);
    moore_s[0]=1; moore_s[1]=2; moore_s[2]=3; moore_s[3]=4; moore_s[4]=2; moore_s[5]=3;
    moore_s[6]=4; moore_s[7]=1; moore_s[8]=2; moore_s[9]=3; moore_s[10]=4;
    mealy_s[0]=1; mealy_s[1]=2; mealy_s[2]=3; mealy_s[3]=1; mealy_s[4]=2; mealy_s[5]=3;
    mealy_s[6]=1; mealy_s[7]=1; mealy_s[8]=2; mealy_s[9]=3; mealy_s[10]=1;

    // ======================= Experiment 1 =======================
    $display("Experiment 1: key_pulse");
    SW = 0; do_reset;
    npulse = 0; maxw = 0;
    press(1, 3); press(1, 50); press(1, 1); press(1, 200); press(1, 20);
    check(dut1.presses == 8'd5, "Ex1 five presses (short and long) -> presses = 5");
    check(npulse == 5,          "Ex1 exactly one pulse per press");
    check(maxw == 1,            "Ex1 pulse is exactly one clock wide");
    check(dut1.level_cnt > 200, "Ex1 level counter counts every clock while held");
    press(0, 5);
    check(dut1.presses == 0 && dut1.level_cnt == 0, "Ex1 KEY0 clears both counters");

    // ======================= Experiment 2 =======================
    $display("Experiment 2: 1011 detector, Moore and Mealy");
    do_reset;
    ok = 1;
    for (i = 0; i <= 10; i = i + 1) begin
      SW[0] = bits[i];
      @(negedge clk);
      if (dut2.z_mealy !== mealy_z[i]) begin ok = 0; $display("    bit %0d: Mealy z before = %b", i+1, dut2.z_mealy); end
      press(1, 4);
      if (dut2.st_moore !== moore_s[i] || dut2.st_mealy !== mealy_s[i] ||
          dut2.z_moore !== (moore_s[i] == 4)) begin
        ok = 0;
        $display("    bit %0d: Moore st %0d z %b, Mealy st %0d", i+1, dut2.st_moore, dut2.z_moore, dut2.st_mealy);
      end
    end
    check(ok, "Ex2 11-bit test table (states and outputs)");
    check(dut2.hits == 8'd3,          "Ex2 three detections (HEX5-4 = 03)");
    check(dut2.history == 8'b10111011, "Ex2 LEDR[7:0] = 1011 1011");

    // ======================= Experiment 3 =======================
    $display("Experiment 3: traffic-light controller");
    SW = 0; do_reset;                                   // 1 tick = 40 clocks
    check(dut3.st == 0 && dut3.ns == 3'b001 && dut3.ew == 3'b100, "Ex3 reset: NS green, EW red");
    check(dut3.t == 4'd8, "Ex3 first phase loaded with 8 s");
    // measure one full cycle
    for (i = 0; i < 6; i = i + 1) dur[i] = 0;
    ok = 1;
    prev_st = dut3.st;
    begin : cycle
      integer n;
      for (n = 0; n < 40*30; n = n + 1) begin
        @(posedge clk); #1;
        if (dut3.tick) dur[prev_st] = dur[prev_st] + 1;
        // safety: exactly one lamp per road, never green/yellow on both
        if (!(onehot3(dut3.ns) && onehot3(dut3.ew)) || (!dut3.ns[2] && !dut3.ew[2])) ok = 0;
        prev_st = dut3.st;
      end
    end
    // after 30 s we are 8 s into the second cycle: phases 1..5 complete
    check(dur[1] == 2 && dur[2] == 1 && dur[3] == 8 && dur[4] == 2 && dur[5] == 1,
          "Ex3 phase durations 2,1,8,2,1 s (NS_G 8 s at start)");
    check(ok, "Ex3 exactly one lamp per road, never green on both roads");
    // pedestrian request: wait for state 0 with t = 7, press KEY1
    do_reset;
    wait (dut3.st == 0 && dut3.t == 4'd7);
    press(1, 3);
    check(dut3.req == 1'b1, "Ex3 pedestrian request remembered (LEDG4 on)");
    @(posedge dut3.tick); @(negedge clk); @(negedge clk);
    check(dut3.t == 4'd2 && dut3.st == 0, "Ex3 green shortened: HEX0 jumps to 2");
    wait (dut3.st == 1); @(negedge clk);
    check(dut3.req == 1'b0, "Ex3 yellow after 2 s, request cleared");
    // press with only 2 s left in EW green: no shortening
    wait (dut3.st == 3 && dut3.t == 4'd2);
    press(1, 3);
    @(posedge dut3.tick); @(negedge clk); @(negedge clk);
    check(dut3.t == 4'd1 && dut3.st == 3, "Ex3 no shortening when 2 s or less are left");
    // fast mode
    SW[17] = 1; do_reset;
    repeat (4*22 + 2) @(posedge dut3.tick);
    @(negedge clk); @(negedge clk);
    check(dut3.st == 0 && dut3.t == 4'd6, "Ex3 SW17: same sequence ten times faster");
    SW[17] = 0;

    // ======================= Experiment 4 =======================
    $display("Experiment 4: ROM scroller");
    SW = 0; do_reset;                                   // 1 char per 64 clocks
    check(dut4.d == {56{1'b1}}, "Ex4 displays blank after reset");
    repeat (5) @(posedge dut4.tick); @(negedge clk); @(negedge clk);
    check(ch(4) == 7'b0001001 && ch(3) == 7'b0000110 && ch(2) == 7'b1000111 &&
          ch(1) == 7'b1000111 && ch(0) == 7'b1000000, "Ex4 HEX4-HEX0 = H E L L O");
    repeat (23) @(posedge dut4.tick); @(negedge clk); @(negedge clk);
    check(dut4.a == 5'd0, "Ex4 address wraps after 28 characters");
    check(ch(7) == 7'b0100100 && ch(4) == 7'b0000010 && ch(3) == 7'b0000000 &&
          ch(0) == 7'b1111111, "Ex4 student ID (..2 1 2 6 8) then 3 blanks");
    SW[2] = 1;                                          // pause
    begin : pause_chk
      reg [55:0] snap; snap = dut4.d;
      repeat (3*64) @(negedge clk);
      check(dut4.d == snap, "Ex4 SW2 pauses the scrolling");
    end
    SW[2] = 0;
    SW[1:0] = 2'd3; @(posedge dut4.tick); i = $time;
    @(posedge dut4.tick);
    check(($time - i) == 8*20, "Ex4 SW[1:0]=11 -> 8 characters per second");
    SW[1:0] = 0;

    // ======================= Experiment 5 =======================
    $display("Experiment 5: RAM recorder and player");
    SW = 0; do_reset;                                   // tick every 8 clocks
    check(dut5.st == 0 && dut5.len == 0 && dut5.addr == 0, "Ex5 reset: REC, len = 0, addr = 0");
    SW[7:0] = 8'h3C; press(1, 3);
    SW[7:0] = 8'hA5; press(1, 3);
    SW[7:0] = 8'h81; press(1, 3);
    check(dut5.len == 3 && dut5.addr == 3, "Ex5 three words stored: len = 3, addr = 3");
    SW[17] = 1; repeat (3) @(negedge clk);
    check(dut5.st == 2, "Ex5 PLAY entered (LEDG1)");
    begin : play_chk
      reg [7:0] seq [0:5]; integer k;
      for (k = 0; k < 6; k = k + 1) begin
        @(posedge dut5.tick); repeat (3) @(negedge clk);
        seq[k] = dut5.q;
      end
      ok = 1;
      for (k = 0; k < 5; k = k + 1)
        if (!((seq[k] == 8'h3C && seq[k+1] == 8'hA5) || (seq[k] == 8'hA5 && seq[k+1] == 8'h81) ||
              (seq[k] == 8'h81 && seq[k+1] == 8'h3C))) ok = 0;
      $display("    played: %h %h %h %h %h %h", seq[0], seq[1], seq[2], seq[3], seq[4], seq[5]);
      check(ok, "Ex5 playback 3C A5 81 3C ... in a loop");
    end
    SW[17] = 0; repeat (3) @(negedge clk);
    SW[7:0] = 8'h0F; press(1, 3);
    check(dut5.len == 4 && dut5.u_ram.mem[3] == 8'h0F, "Ex5 fourth word 0F appended (len = 4)");
    for (i = 4; i < 20; i = i + 1) begin SW[7:0] = i; press(1, 3); end
    check(dut5.len == 16 && g5[2] == 1'b1, "Ex5 memory full at len = 16 (LEDG2), extra stores ignored");
    check(dut5.u_ram.mem[15] == 8'd15, "Ex5 last word stored at address F");
    press(0, 3);
    SW[17] = 1; repeat (5) @(negedge clk);
    check(dut5.len == 0 && dut5.st == 0 && g5[0] == 1'b1, "Ex5 after clear PLAY is not entered");
    SW[17] = 0;

    $display("----------------------------------------------");
    $display("%0d checks, %0d errors : %0s", checks, errors, errors == 0 ? "ALL PASS" : "FAILED");
    $finish;
  end
endmodule
