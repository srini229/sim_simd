// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
module \case$1  (x0, x1, e0, e1);
  input [0:0] x0;
  wire [0:0] t0;  // a comment
  wire n3;
  wire signed [1:2] t5;
  wire w_19;  // a comment
  wire w_2;  // a comment
  input x1;  // a comment
  wire t4; /* a comment */
  wire w_20;
  output e0;
  wire t1, t2, t3;
  wire n17;  // a comment
  output [0:1] e1;
  aoi21 U_17 (.Y(w_19), .a(t4), .b(\g$7 ), .c(\g$9 )); /* a comment */
  and2 U_14 (.a(w_4), .b(n12), .O(e0));  // a comment
  nand2 \inst$6  (.Y(n8), .b(\g$7 ), .a(w_2));
  aoi22 \inst$3  (.c(w_2),
      .d(n3), .b(\x0[0] ), .a(x1), .Y(\n.5 ));
  (* keep *) nand2 \inst$16  (.a(n17), .Y(e1[0]), .b(n12)); /* a comment */
  (* keep *) or3 u19 (.O(t2), .a(e1[0]), .c(\t5[2] ), .b(t5[1]));
  xor2 \inst$0  (.b(x1), .O(w_2), .a(x0[0]));
  oai22 \inst$18  (.a(\g$9 ), .b(n8), .d(w_19), .c(t4), .Y(w_20)); /* a comment */
  and4 U_8 (.b(n8), .c(\g$7 ), .a(w_2), .O(t5[2]), .d(x1));
  (* keep *) or3 \inst$2  (.a(n3), .O(w_4), .c(x0[0]), .b(x1)); /* a comment */
  muxb U_15 (.\d[1] (n8), .\d[0] (\g$9 ), .s(\g$15 ), .Z(n17));  // a comment
  (* keep *) oai21 u5 (.Y(\g$7 ), .a(x1), .b(w_4), .c(w_2));
  nor2 \inst$13  (.a(t5[2]),
      .b(\t5[1] ), .Z(\g$15 ));  // a comment
  (* keep *) or2 \inst$10  (.a(x0[0]), .b(w_2), .O(n12)); /* a comment */
  aoi22 u11 (.Y(\n.13 ), .b(\g$9 ), .a(x0[0]), .d(\g$7 ), .c(n12));  // a comment
  (* keep *) tie1 u7 (.O(\g$9 ));
  (* keep *) or3 u12 (.O(t3), .b(n12), .c(\g$9 ), .a(n8));  // a comment
  nor2 U_9 (.Z(t4), .a(\t5[2] ), .b(\g$9 ));
  xor4 \inst$4  (.d(x0[0]), .b(w_4), .c(n3), .a(w_2), .O(t5[1]));  // a comment
  xor3 \inst$1  (.a(x1), .c(x0[0]), .b(w_2), .O(n3));
  assign e1[1] = e0; /* a comment */
endmodule
