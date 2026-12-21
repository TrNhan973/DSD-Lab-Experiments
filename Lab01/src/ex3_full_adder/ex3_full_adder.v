module full_adder_DF(input a, b, cin, output S, Cout);
  assign S = a ^ b ^ cin;
  assign Cout = (a & b) | (b & cin) | (a & cin);
endmodule

module full_adder_BH1 (input wire A, B, Cin, output reg S, output reg Cout);
 always @(A or B or Cin)
  begin 

   case ({A,B,Cin}) 
     3'b000: begin S = 0; Cout = 0; end 
     3'b001: begin S = 1; Cout = 0; end 
     3'b010: begin S = 1; Cout = 0; end 
     3'b011: begin S = 0; Cout = 1; end 
     3'b100: begin S = 1; Cout = 0; end 
     3'b101: begin S = 0; Cout = 1; end 
     3'b110: begin S = 0; Cout = 1; end 
     3'b111: begin S = 1; Cout = 1; end 
   endcase 
  end
endmodule

module full_adder( A, B, Cin, S, Cout);

input wire A, B, Cin;
output reg S, Cout;

always @(A or B or Cin)
begin
 if(A==0 && B==0 && Cin==0)
  begin
   S=0;
   Cout=0;
  end

 else if(A==0 && B==0 && Cin==1)
  begin
   S=1;
   Cout=0;
  end

 else if(A==0 && B==1 && Cin==0)
  begin
   S=1;
   Cout=0;
  end

 else if(A==0 && B==1 && Cin==1)
  begin
   S=0;
   Cout=1;
  end

 else if(A==1 && B==0 && Cin==0)
  begin
   S=1;
   Cout=0;
  end

 else if(A==1 && B==0 && Cin==1)
  begin
   S=0;
   Cout=1;
  end

 else if(A==1 && B==1 && Cin==0)
  begin
   S=0;
   Cout=1;
  end

 else if(A==1 && B==1 && Cin==1)
  begin
   S=1;
   Cout=1;
  end

end

endmodule

module full_adder_BH(a,b,c,sum,carry);
output sum,carry;
input  a,b,c;
    reg    sum,carry;
always @ (a,b,c) 
  begin
sum   <= a^ b^c;
carry <=(a&b) | (b&c) | (c&a);
  end
endmodule

module full_adder_STRU(A,B,Cin,Sum,Carry);
output Sum,Carry;
input A,B,Cin;
wire x,y,z;
xor g1(x,A,B);
            xor g2(Sum,x,Cin);
and g3(y,x,Cin);
and g4(z,A,B);
or  g5(Carry,y,z);
endmodule
