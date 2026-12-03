// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
(* top = 1 *)
module top (x0, x1, x2, x3, x4, x5, x6, e0);
  wire t2;
  input wire x2, x3, x4;  // a comment
  output [1:10] e0;
  wire [1:4] t1;
  input wire signed [1:9] x6;
  wire n55;
  wire w_40; /* a comment */
  wire n33;  // a comment
  input x0, x1;
  wire w_61; /* a comment */
  wire n65; /* a comment */
  input signed [0:1] x5;  // a comment
  wire w_46;
  wire n50;
  wire n56;
  wire w_16;
  wire signed [2:1] t0;
  wire w_32;
  wire n44; /* a comment */
  wire n27;  // a comment
  wire n38;
  inv U_30 (.O(w_46), .a(n33));
  maj3 u3 (.a(x2),
      .b(x1), .O(\g$19 ), .c(t2));
  maj3 \inst$5  (.a(x6[3]), .O(\g$21 ), .c(\g$19 ), .b(\x5[1] )); /* a comment */
  inv \inst$57  (.O(e0[1]), .a(\n.72 ));
  and2 U_1 (.O(t2), .a(x0), .b(x6[9]));
  xor3 U_8 (.a(x4), .O(t1[3]), .b(x6[4]), .c(w_23));
  maj3 \inst$56  (.b(\g$53 ),
      .c(\n.70 ), .O(\n.72 ), .a(n31));
  maj3 u9 (.c(w_23), .O(\t1[4] ), .b(x6[4]), .a(x4));  // a comment
  (* keep *) maj3 u48 (.O(\n.64 ), .a(t1[3]), .b(\n.49 ), .c(n62));  // a comment
  xor3 u27 (.c(w_42), .b(x6[5]), .a(x6[7]), .O(\n.43 ));
  assign \e0[4]  = \n.67 ;
  and2 U_20 (.O(\g$36 ),
      .b(\x6[6] ), .a(x3));
  xor3 U_4 (.a(x6[3]), .c(\g$19 ), .O(t1[1]), .b(\x5[1] ));  // a comment
  xor3 u14 (.a(x6[7]), .b(\x6[5] ), .c(t0[1]), .O(\g$30 ));
  xor3 u23 (.b(x6[1]),
      .O(\n.39 ), .c(n38), .a(x6[2])); /* a comment */
  xor3 \inst$49  (.O(n65),
      .c(\n.64 ), .b(n50), .a(\g$26 ));
  (* keep *) maj3 u15 (.c(t0[1]), .O(n31), .b(x6[5]), .a(x6[7]));  // a comment
  (* keep *) xor3 \inst$2  (.c(t2), .a(x2), .O(w_18), .b(x1)); /* a comment */
  maj3 \inst$40  (.O(n56), .b(\n.45 ), .c(1'b1), .a(w_16));
  assign e0[7] = w_61;
  xor3 U_45 (.O(w_61),
      .a(t1[2]), .c(\n.60 ), .b(w_48));  // a comment
  or2 u18 (.O(\g$34 ), .a(x6[3]), .b(x5[1]));  // a comment
  (* keep *) inv u37 (.a(n44), .O(\g$53 ));
  (* keep *) maj3 U_54 (.c(\n.68 ), .b(\n.52 ), .a(\g$30 ), .O(\n.70 ));
  xor3 U_43 (.b(\n.47 ), .c(\g$58 ), .a(t1[1]), .O(e0[8]));  // a comment
  (* keep *) maj3 \inst$50  (.O(\g$66 ), .a(\g$26 ), .b(n50), .c(\n.64 ));  // a comment
  maj3 \inst$11  (.O(n27), .c(t1[4]), .b(x6[1]), .a(x6[2]));
  (* keep *) xor3 u6 (.c(\g$21 ), .O(\t1[2] ), .b(x6[6]), .a(x3)); /* a comment */
  or2 U_16 (.a(x0),
      .b(x6[9]), .O(w_32));
  xor3 U_55 (.a(n31), .O(e0[2]), .c(\n.70 ), .b(\g$53 ));
  maj3 U_52 (.c(\g$66 ),
      .a(t0[2]), .O(\n.68 ), .b(\g$51 ));
  assign e0[5:6] = {n65, w_63};
  xor3 u10 (.c(t1[4]), .O(\g$26 ), .a(x6[2]), .b(x6[1])); /* a comment */
  assign e0[10] = n55;
  (* keep *) maj3 U_26 (.c(w_40), .a(x5[0]), .O(w_42), .b(x6[8]));
  inv U_33 (.O(\n.49 ), .a(\g$37 ));
  inv \inst$29  (.a(w_32),
      .O(\n.45 ));
  xor3 U_12 (.b(x6[8]), .O(\t0[2] ), .a(x5[0]), .c(n27)); /* a comment */
  inv \inst$32  (.a(w_35),
      .O(w_48));  // a comment
  xor3 u39 (.a(w_16), .c(1'b1), .b(\n.45 ), .O(n55));
  xor3 \inst$41  (.a(w_18), .c(n56), .O(e0[9]), .b(w_46));
  or2 u17 (.O(n33), .a(x2), .b(x1));
  xor2 u0 (.a(x0), .O(w_16), .b(x6[9])); /* a comment */
  (* keep *) inv \inst$35  (.a(\g$41 ), .O(\g$51 ));
  maj3 \inst$13  (.b(x6[8]), .c(n27), .a(x5[0]), .O(t0[1]));
  xor3 \inst$53  (.a(\g$30 ), .c(\n.68 ), .O(\e0[3] ), .b(\n.52 ));
  maj3 u24 (.O(w_40),
      .a(x6[2]), .b(x6[1]), .c(n38));
  maj3 u42 (.O(\g$58 ), .b(w_46), .a(w_18), .c(n56));
  maj3 \inst$7  (.O(w_23), .b(x6[6]), .a(x3), .c(\g$21 ));  // a comment
  (* keep *) inv \inst$31  (.a(\g$34 ), .O(\n.47 ));
  inv U_36 (.O(\n.52 ), .a(\n.43 ));
  maj3 U_44 (.O(\n.60 ), .c(\g$58 ), .b(\n.47 ), .a(t1[1])); /* a comment */
  (* keep *) xor3 U_47 (.c(n62), .O(w_63), .b(\n.49 ), .a(t1[3])); /* a comment */
  xor3 u51 (.a(t0[2]), .O(\n.67 ), .c(\g$66 ), .b(\g$51 ));  // a comment
  xor3 \inst$21  (.b(x6[4]), .O(\g$37 ), .c(\g$36 ), .a(x4)); /* a comment */
  xor3 U_25 (.c(w_40), .O(\g$41 ), .b(\x6[8] ), .a(x5[0]));
  inv \inst$34  (.O(n50), .a(\n.39 )); /* a comment */
  or2 u19 (.b(x6[6]), .a(x3), .O(w_35));
  maj3 u22 (.a(x4), .O(n38), .b(\x6[4] ), .c(\g$36 )); /* a comment */
  maj3 \inst$28  (.b(\x6[5] ), .a(x6[7]), .c(w_42), .O(n44));
  maj3 \inst$46  (.b(w_48), .a(t1[2]), .O(n62), .c(\n.60 )); /* a comment */
endmodule
