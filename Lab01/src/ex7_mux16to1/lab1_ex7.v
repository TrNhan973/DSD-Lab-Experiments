module lab1_ex7(SW,KEY,LEDG,LEDR);
input[17:0] SW;
input[3:0] KEY;
output[7:0] LEDG;
output[17:0] LEDR;
assign LEDR=SW;
wire [3:0] s = ~KEY;   // KEY is active-low
mux16_structural DUT(SW[15:0],s,LEDG[0]);
assign LEDG[7:4]=s;
endmodule
