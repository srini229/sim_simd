// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
(* top = 1 *)
module \case$1  (x0, x1, e0);
  input [3:0] x1;
  wire w_24;
  wire n6;
  wire n41;
  wire signed [0:0] t4;
  wire [3:0] t0;
  wire w_22;
  wire w_20;
  input wire [1:1] x0;
  wire [0:3] t1;  // a comment
  output wire signed [5:0] e0;
  wire w_28;
  wire t2, t3; /* a comment */
  wire n42;
  mux2 U_28 (.O(\g$33 ),
      .s(n6), .a(\g$5 ), .b(e0[2]));
  nor3 \inst$16  (.c(\t4[0] ), .a(\g$5 ), .Y(n21), .b(x1[3]));  // a comment
  xnor2 \inst$8  (.a(n6), .O(\n.13 ), .b(w_11));
  ao222 u27 (.b(\g$31 ), .a(\g$30 ), .d(w_11), .c(\t1[1] ), .O(e0[2]), .f(\g$27 ), .e(w_28)); /* a comment */
  nor3 u26 (.a(\t1[1] ), .c(w_24), .b(x1[3]), .Y(\g$31 ));
  xor2 u4 (.O(\n.9 ), .b(\g$5 ), .a(x1[0]));
  muxb U_34 (.\d[1] (\g$30 ), .s(t1[2]), .\d[0] (\g$36 ), .Z(\n.39 ));  // a comment
  xnor2 u7 (.b(x1[3]),
      .a(w_11), .O(t4[0]));  // a comment
  and3 U_6 (.c(\g$5 ),
      .a(n6), .b(\g$8 ), .O(w_11));
  tie1 u5 (.O(\n.10 ));  // a comment
  xor4 U_1 (.c(\g$5 ), .b(x1[3]), .a(x0[1]), .O(n6), .d(x1[0]));
  buf \inst$20  (.Y(e0[3]),
      .a(t3));  // a comment
  and3 \inst$18  (.b(\n.15 ), .c(w_20), .O(t1[1]), .a(\n.9 ));
  nand3 u33 (.Y(t1[3]), .b(\g$27 ), .c(e0[0]), .a(\g$30 ));
  or2 U_23 (.a(w_24), .b(t1[1]), .O(w_28)); /* a comment */
  muxb u3 (.\d[1] (x1[3]), .\d[0] (\g$5 ), .s(\x1[2] ), .Z(\g$8 ));
  xor3 U_17 (.a(x1[2]), .b(w_20), .O(w_22), .c(n6));
  xor4 U_14 (.O(t1[0]), .a(\g$5 ), .b(\n.16 ), .d(t4[0]), .c(\g$17 ));
  or3 \inst$10  (.O(\n.15 ),
      .c(\n.9 ), .a(\g$8 ), .b(w_11));
  assign t1[2] = 1'b1;
  nor3 \inst$19  (.b(n6), .Y(w_24), .c(\n.13 ), .a(t1[0]));  // a comment
  nor3 \inst$9  (.Y(t3), .c(n6), .b(x1[1]), .a(\n.9 ));  // a comment
  xor2 u31 (.a(e0[3]), .O(\g$36 ), .b(n6));  // a comment
  ao222 u13 (.d(t4[0]), .a(t3), .e(\n.13 ), .c(w_11), .b(n6), .f(\g$7 ), .O(t2));
  (* keep *) and3 U_0 (.a(x0[1]), .b(x1[1]), .O(\g$5 ), .c(x1[3]));
  buf \inst$36  (.a(\g$5 ), .Y(n41));
  mux2 U_25 (.a(\g$27 ), .s(\g$5 ), .b(\n.9 ), .O(\g$30 ));
  and4 u22 (.O(\g$27 ), .c(\n.16 ), .a(n21), .d(\g$17 ), .b(w_20));
  (* keep *) maj3 \inst$15  (.c(t1[0]), .a(t3), .b(\n.9 ), .O(w_20));
  (* keep *) or4 u30 (.b(\g$7 ), .c(\g$34 ), .d(\g$27 ), .O(e0[0]), .a(t1[2]));
  xnor2 u29 (.a(t2),
      .O(\g$34 ), .b(\g$33 )); /* a comment */
  (* keep *) xor4 \inst$32  (.b(\g$27 ),
      .c(t1[2]), .O(\g$37 ), .d(\g$36 ), .a(1'b0));
  and3 \inst$37  (.b(t1[2]), .a(\g$36 ), .O(n42), .c(n41));  // a comment
  and2 \inst$35  (.a(\g$8 ), .O(e0[1]), .b(e0[0]));
  (* keep *) xnor2 U_12 (.a(t3), .O(\g$17 ), .b(x1[0]));  // a comment
  orn2 U_11 (.b(\n.10 ), .O(\n.16 ), .a(x1[2]));
  assign {e0[5], e0[4]} = {\g$33 , w_28};
  (* keep *) aoi22 u2 (.Y(\g$7 ), .a(n6), .b(x0[1]), .d(x1[2]), .c(\x1[0] ));
endmodule
