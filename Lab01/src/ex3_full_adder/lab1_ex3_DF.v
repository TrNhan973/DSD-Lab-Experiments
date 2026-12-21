module lab1_ex3_DF(SW,LEDG,LEDR);
input[17:0] SW;
output[7:0] LEDG;
output[17:0] LEDR;
assign LEDR=SW;
full_adder_DF DUT(SW[0],SW[1],SW[2],LEDG[0],LEDG[1]);
endmodule
