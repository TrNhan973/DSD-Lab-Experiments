// N-bit ALU: same operation table as alu4, width set by a parameter
module alu_n #(parameter N = 4)
  (input  [N-1:0] a, input [N-1:0] b, input [2:0] op,
   output reg [N-1:0] y, output reg c, output reg v,
   output z, output n);
  reg [N:0] t;                                  // N+1 bits keep the carry
  always @(*) begin
    t = {(N+1){1'b0}}; y = {N{1'b0}}; c = 1'b0; v = 1'b0;
    case (op)
      3'b000: begin t = {1'b0, a} + {1'b0, b};        y = t[N-1:0]; c = t[N];
                    v = (a[N-1] == b[N-1]) && (y[N-1] != a[N-1]); end
      3'b001: begin t = {1'b0, a} + {1'b0, ~b} + 1'b1; y = t[N-1:0]; c = t[N];
                    v = (a[N-1] != b[N-1]) && (y[N-1] != a[N-1]); end
      3'b010: y = a & b;
      3'b011: y = a | b;
      3'b100: y = a ^ b;
      3'b101: y = ~a;
      3'b110: begin y = {a[N-2:0], 1'b0}; c = a[N-1]; end
      3'b111: begin y = {1'b0, a[N-1:1]}; c = a[0];   end
      default: ;
    endcase
  end
  assign z = (y == {N{1'b0}});
  assign n = y[N-1];
endmodule
