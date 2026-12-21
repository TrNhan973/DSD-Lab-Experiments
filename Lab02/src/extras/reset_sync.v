// Reset synchronizer: asynchronous assertion, synchronous de-assertion
module reset_sync (input clk, input rst_n_in, output rst_n_out);
  reg [1:0] sync;
  always @(posedge clk or negedge rst_n_in)
    if (!rst_n_in) sync <= 2'b00;            // assert immediately
    else           sync <= {sync[0], 1'b1};  // release after two clean edges
  assign rst_n_out = sync[1];
endmodule
