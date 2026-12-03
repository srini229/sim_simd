// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
(* top = 1 *)
module miter (x0, x1, e0, e1, e2);
  output e0, e1, e2;
  input wire signed [7:0] x0;  // a comment
  wire signed [8:5] t0;
  input wire [0:0] x1;
  (* keep *) and3 u2 (.b(x0[5]), .a(x0[2]), .c(x0[0]), .O(\n.11 )); /* a comment */
  tie0 U_0 (.O(\g$9 ));  // a comment
  assign e0 = \g$9 ;
  assign e2 = \n.11 ;
  assign e1 = 1'b0; /* a comment */
endmodule
