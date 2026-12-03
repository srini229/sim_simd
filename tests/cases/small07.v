// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
(* top = 1 *)
module \case$1  (x0, e0);
  wire n32;
  wire n50;  // a comment
  wire n15;
  wire n54; /* a comment */
  output [6:1] e0;  // a comment
  wire w_13;  // a comment
  wire signed [0:1] t3;  // a comment
  wire t0, t1; /* a comment */
  wire [0:3] t2;
  wire w_28; /* a comment */
  input [0:6] x0;
  wire w_18; /* a comment */
  wire w_8;
  wire w_43;  // a comment
  xor2 U_2 (.a(x0[2]), .b(x0[0]), .O(n9)); /* a comment */
  ao222 \inst$34  (.b(\x0[3] ), .f(\t2[0] ), .O(n41), .e(n29), .d(n22), .a(w_7), .c(\n.36 ));
  (* keep *) and4 u28 (.c(\n.27 ), .O(t1), .d(n29), .b(w_26), .a(w_7));
  (* keep *) tie1 \inst$22  (.O(n29)); /* a comment */
  oai21 \inst$19  (.c(n22), .Y(w_26), .a(\g$20 ), .b(t3[1]));
  xor2 U_15 (.a(\g$12 ), .O(n22), .b(\n.10 )); /* a comment */
  (* keep *) maj3 U_5 (.O(\g$12 ), .b(x0[6]), .a(x0[1]), .c(\g$11 ));
  xor2 u29 (.a(\n.30 ),
      .O(\n.36 ), .b(\n.10 ));
  orn2 u37 (.O(n44), .a(n39), .b(t3[0]));  // a comment
  or3 u33 (.O(e0[2]), .a(w_8), .c(n32), .b(x0[1]));
  or2 \inst$32  (.b(n29), .a(\n.34 ), .O(n39));
  oai22 \inst$42  (.Y(n49),
      .d(n44), .c(\n.48 ), .b(e0[4]), .a(n39));  // a comment
  xor4 U_44 (.d(n44), .O(\g$51 ), .a(\g$45 ), .c(n50), .b(\n.21 ));  // a comment
  xor3 \inst$43  (.a(x0[4]), .c(\n.21 ), .b(n41), .O(n50));  // a comment
  nor2 u14 (.Z(\n.21 ),
      .a(n16), .b(\g$12 ));  // a comment
  orn2 \inst$36  (.b(x0[3]), .a(t0), .O(w_43)); /* a comment */
  and4 U_11 (.c(w_8), .d(\g$12 ), .a(w_13), .b(\n.10 ), .O(w_18));  // a comment
  xor2 \inst$6  (.a(x0[2]), .O(w_13), .b(w_8));
  mux4 u10 (.O(t3[0]), .d(w_7), .c(\g$11 ), .a(w_8), .s1(x0[5]), .b(n15), .s0(\n.10 ));
  mix6 U_41 (.O(\n.48 ), .d(w_38), .a(\g$20 ), .b(n39), .e(e0[2]), .c(w_8), .f(t0));
  xor2 u13 (.b(w_18), .a(n9), .O(\g$20 ));  // a comment
  and3 \inst$30  (.a(n29),
      .O(\n.37 ), .c(x0[3]), .b(\n.21 ));
  oai22 u45 (.a(n44),
      .c(n50), .b(e0[4]), .d(\n.48 ), .Y(n52));
  xor3 U_35 (.a(\n.36 ), .c(e0[2]), .O(t0), .b(w_38));
  (* keep *) or3 u48 (.a(n44), .c(t2[1]), .O(w_55), .b(n41));
  aoi22 u9 (.Y(n16), .b(x0[5]), .a(x0[2]), .d(\g$14 ), .c(\n.10 ));
  and2 u47 (.O(n54), .a(x0[4]), .b(t0));  // a comment
  inv U_26 (.a(x0[2]), .O(w_33));
  oai22 u1 (.Y(w_8),
      .c(x0[1]), .a(x0[5]), .d(w_7), .b(x0[0]));
  inv U_31 (.a(t1), .O(w_38)); /* a comment */
  inv u8 (.O(n15), .a(\g$14 ));
  mux2 \inst$3  (.O(\n.10 ), .b(x0[4]), .a(x0[1]), .s(x0[5])); /* a comment */
  (* keep *) buf u17 (.Y(\t2[1] ),
      .a(\g$20 )); /* a comment */
  mix6 U_27 (.d(\n.30 ), .a(x0[0]), .O(\n.34 ), .f(\x0[4] ), .b(w_33), .e(n16), .c(x0[6]));  // a comment
  xor4 U_39 (.d(t1), .c(w_38), .O(e0[4]), .b(e0[2]), .a(n44));
  ao222 U_38 (.a(t0), .c(n9), .e(\n.34 ), .d(n39), .O(\g$45 ), .b(n29), .f(w_33));
  inv U_24 (.a(t3[1]), .O(t2[3]));
  xnor2 \inst$46  (.b(\g$45 ), .O(n53), .a(n44));
  nand3 U_4 (.a(x0[5]), .b(x0[3]), .c(w_7), .Y(\g$11 ));
  xor3 u23 (.b(w_26),
      .a(w_18), .O(\n.30 ), .c(t2[0]));
  orn2 u16 (.O(t2[0]), .b(t3[1]), .a(t3[0]));  // a comment
  (* keep *) muxb \inst$18  (.s(n9),
      .\d[0] (x0[4]), .\d[1] (\g$11 ), .Z(\t2[2] ));
  (* keep *) nor2 \inst$49  (.b(n49), .Z(\n.56 ), .a(n53));
  and3 \inst$12  (.c(n15), .a(w_8), .b(n16), .O(\t3[1] ));
  assign e0[3] = 1'b0;  // a comment
  nand2 u25 (.a(\n.21 ), .Y(n32), .b(t2[3]));  // a comment
  assign e0[1] = \n.21 ;
  assign e0[6:5] = {t0, n49}; /* a comment */
  (* keep *) nor3 u0 (.b(x0[0]),
      .a(x0[4]), .Y(w_7), .c(x0[3]));  // a comment
  or3 u21 (.O(w_28), .a(\n.21 ), .b(n16), .c(\t2[1] ));
  xor4 u7 (.c(x0[1]), .O(\g$14 ), .d(\x0[5] ), .a(\n.10 ), .b(w_7));
  oai22 u20 (.c(n22), .a(n16), .Y(\n.27 ), .d(w_18), .b(t3[1]));
endmodule
