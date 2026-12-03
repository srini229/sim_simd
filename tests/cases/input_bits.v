// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
(* top = 1 *)
module top (x0, e0, e1, e2, e3, e4, e5, e6);
  output [1:0] e0; /* a comment */
  output e1, e2;
  output wire e3,
      e4, e5;
  wire t0, t1, t2;
  wire signed [2:1] t3;
  input [15:5] x0;
  output e6;
  assign e3 = \n.13 ;  // a comment
  assign e0[0] = x0[14];
  assign e2 = x0[11];
  assign e6 = t3[1]; /* a comment */
  (* keep *) inv \inst$1  (.O(e0[1]), .a(x0[15])); /* a comment */
  assign e1 = \t3[2] ;
  (* keep *) and2 U_4 (.b(x0[13]), .a(t3[2]), .O(t3[1]));  // a comment
  tie1 \inst$2  (.O(\n.13 ));
  tie0 U_3 (.O(e5)); /* a comment */
  xor3 U_0 (.a(x0[7]), .c(x0[8]), .O(t3[2]), .b(\x0[9] )); /* a comment */
  assign e4 = t3[2]; /* a comment */
endmodule
