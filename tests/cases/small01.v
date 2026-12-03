// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
module miter (x0, e0, e1);
  wire t0;
  wire n2;
  wire [5:10] t1; /* a comment */
  output wire [0:0] e0;  // a comment
  input x0;  // a comment
  output e1;  // a comment
  wire n5;  // a comment
  (* keep *) inv U_7 (.a(x0),
      .O(\t1[5] )); /* a comment */
  and3 U_8 (.c(w_3), .b(w_6), .a(1'b1), .O(\g$9 ));
  assign e0[0] = t1[7];
  xor2 U_2 (.O(w_3), .b(\n.1 ), .a(x0)); /* a comment */
  nor2 U_4 (.b(x0), .Z(n5), .a(w_3));
  xor2 u11 (.O(e1), .b(\g$7 ), .a(x0));
  (* keep *) ao222 U_6 (.a(w_6), .d(n2), .O(\g$7 ), .e(1'b1), .c(x0), .f(\n.1 ), .b(n5));  // a comment
  nor3 u9 (.a(\g$9 ), .Y(t1[6]), .c(n5), .b(\n.1 ));
  mix6 \inst$13  (.O(n14), .b(w_3), .f(e1), .c(t1[7]), .e(n5), .d(\g$9 ), .a(n2)); /* a comment */
  (* keep *) and3 u12 (.b(x0), .a(t1[6]), .c(\g$9 ), .O(t1[7])); /* a comment */
  andn2 U_1 (.b(x0), .O(n2), .a(\n.1 ));
  muxb \inst$5  (.\d[0] (n5),
      .\d[1] (1'b1), .Z(w_6), .s(x0));
  inv \inst$0  (.a(x0), .O(\n.1 )); /* a comment */
endmodule
