module lab1_ex2_DF(SW,LEDG,LEDR);
input[17:0] SW;
output[7:0] LEDG;
output[17:0] LEDR;
assign LEDR=SW;
half_adder_dataflow DUT(SW[0],SW[1],LEDG[0],LEDG[1]);
endmodule
