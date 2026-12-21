module lab1_ex5_BH(SW,LEDG,LEDR);
input[17:0] SW;
output[7:0] LEDG;
output[17:0] LEDR;
assign LEDR=SW;
mux21_Behavioural DUT(SW[0],SW[1],SW[2],LEDG[0]);
endmodule
