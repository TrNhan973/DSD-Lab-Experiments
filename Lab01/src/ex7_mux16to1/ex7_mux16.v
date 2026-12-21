module mux16_structural(in,s,y);
input [15:0] in;
input [3:0] s;
output y;
wire [3:0] m;
mux41_strutural M0 (in[0],  in[1],  in[2],  in[3],  s[0],s[1],m[0]);
mux41_strutural M1 (in[4],  in[5],  in[6],  in[7],  s[0],s[1],m[1]);
mux41_strutural M2 (in[8],  in[9],  in[10], in[11], s[0],s[1],m[2]);
mux41_strutural M3 (in[12], in[13], in[14], in[15], s[0],s[1],m[3]);
mux41_strutural M4 (m[0],m[1],m[2],m[3],s[2],s[3],y);
endmodule
