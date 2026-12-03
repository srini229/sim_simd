// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
(* top = 1 *)
module top (x0, e0, e1);
  wire signed [3:0] t0; /* a comment */
  input wire signed [4:0] x0;
  output wire [1:0] e0;  // a comment
  wire [2:0] t1;
  wire n3;
  output wire e1; /* a comment */
  tie1 U_0 (.O(n3));  // a comment
  assign e1 = \n.5 ;
  (* keep *) tie1 \inst$2  (.O(\n.5 ));
  assign n4 = 1'b0; /* a comment */
  assign e0[1:0] = {n4, n3}; /* a comment */
endmodule
