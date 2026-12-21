// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
module \case$1  (x0, e0, e1, e2, e3, e4, e5, e6);
  output e0, e1;  // a comment
  output wire e2, e3, e4;
  wire t0; /* a comment */
  output signed [0:1] e5; /* a comment */
  wire t1;  // a comment
  input [0:13] x0;
  output wire e6;  // a comment
  wire [5:12] t2;
  wire n15;
  assign e6 = \e5[0] ;
  (* keep *) xor3 u3 (.b(x0[2]),
      .c(x0[10]), .O(e5[1]), .a(x0[7]));
  assign e1 = e3;
  (* keep *) xor3 U_0 (.b(x0[12]), .a(x0[1]), .O(\n.14 ), .c(\x0[13] ));  // a comment
  xor2 \inst$2  (.b(x0[11]), .a(n15), .O(e2));
  and3 \inst$1  (.O(n15),
      .a(x0[0]), .b(x0[9]), .c(\x0[8] ));
  assign e0 = w_20;
  assign e4 = e3; /* a comment */
  tie0 \inst$5  (.O(e3)); /* a comment */
  (* keep *) or2 U_6 (.a(e5[0]), .O(w_20), .b(\n.14 ));  // a comment
  and4 \inst$4  (.b(x0[5]), .O(e5[0]), .d(x0[6]), .a(x0[4]), .c(x0[3]));
endmodule
