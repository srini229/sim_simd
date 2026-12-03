// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
(* top = 1 *)
module top (x0, x1, x2, x3, x4, x5, x6, x7, e0, e1, e2, e3, e4, e5, e6, e7);
  wire n26;
  wire n18;
  input x3;  // a comment
  output e0, e1, e2; /* a comment */
  output [0:2] e3;
  wire w_22;  // a comment
  input wire [1:2] x2; /* a comment */
  wire w_32; /* a comment */
  wire w_53; /* a comment */
  wire [4:0] t0;
  output e4, e5;
  wire w_58; /* a comment */
  output signed [0:0] e6;  // a comment
  wire n42; /* a comment */
  wire w_60;
  input wire x5, x6, x7; /* a comment */
  output e7;
  wire w_63;
  input wire signed [2:1] x4; /* a comment */
  input x1; /* a comment */
  wire n20;
  input wire [2:0] x0;
  wire w_51; /* a comment */
  wire n38;
  (* keep *) mux4 \inst$25  (.O(\n.37 ), .d(x2[1]), .b(x0[2]), .a(t0[3]), .s1(x1), .c(\n.30 ), .s0(t0[4]));
  or4 U_54 (.O(\g$66 ), .c(w_60), .a(w_63), .b(n47), .d(\n.30 ));  // a comment
  ao222 u57 (.f(\n.15 ), .a(\g$27 ), .d(\n.61 ), .b(\g$40 ), .c(w_63), .e(n42), .O(\n.69 ));
  oai21 u18 (.a(n13), .Y(\n.30 ), .c(x2[2]), .b(x0[1]));
  aoi22 \inst$20  (.a(\x4[1] ),
      .b(x5), .d(x6), .Y(w_32), .c(t0[4])); /* a comment */
  (* keep *) or3 U_14 (.c(n13), .O(n26), .b(x4[2]), .a(w_22));
  inv \inst$0  (.a(x1), .O(\n.12 )); /* a comment */
  orn2 u9 (.O(\n.21 ), .b(x0[0]), .a(x2[2]));
  oai22 \inst$52  (.a(\g$52 ), .c(\n.35 ), .b(\t0[0] ), .d(\n.61 ), .Y(n64));
  inv U_31 (.a(\n.12 ), .O(n43));  // a comment
  assign e2 = \n.67 ;
  xnor2 \inst$7  (.a(\n.15 ), .b(x0[2]), .O(t0[2]));
  or2 U_35 (.a(n18),
      .O(n47), .b(\n.31 ));
  nor3 U_47 (.b(x6), .a(n26), .c(x4[2]), .Y(n59)); /* a comment */
  mux2 U_10 (.a(x4[2]),
      .b(x0[2]), .s(x3), .O(w_22));
  aoi22 \inst$51  (.b(n38), .d(x6), .c(w_32), .Y(w_63), .a(w_53));  // a comment
  and2 U_33 (.b(t0[4]), .O(n45), .a(n33)); /* a comment */
  and3 \inst$13  (.c(n13),
      .O(\g$25 ), .b(\n.23 ), .a(x6));
  xor2 u6 (.a(\g$14 ), .b(x2[1]), .O(n18));
  buf U_1 (.a(\x2[2] ), .Y(n13));
  (* keep *) buf U_32 (.Y(\n.44 ), .a(x7)); /* a comment */
  xor2 u37 (.a(n13), .b(\g$48 ), .O(e6[0]));
  nor2 \inst$5  (.a(x7), .b(\n.12 ), .Z(t0[3]));
  tie1 \inst$30  (.O(n42));
  and2 \inst$2  (.a(\n.12 ), .b(n13), .O(\g$14 ));  // a comment
  muxb \inst$59  (.\d[0] (\g$14 ),
      .Z(\n.71 ), .s(w_22), .\d[1] (\n.28 ));
  mux4 U_56 (.a(n64), .O(\g$68 ), .b(1'b0), .c(\t0[3] ), .d(\n.65 ), .s1(t0[2]), .s0(x1));  // a comment
  ao22 U_19 (.c(x2[2]), .a(x5), .d(x1), .b(\n.30 ), .O(\n.31 ));
  or4 u23 (.a(n13), .d(w_22), .b(t0[0]), .c(\g$27 ), .O(\n.35 ));
  andn2 \inst$8  (.O(n20), .b(n13), .a(x2[2]));
  orn2 u40 (.O(\g$52 ), .b(\g$48 ), .a(x0[0]));
  or2 u4 (.a(\n.15 ), .O(t0[4]), .b(\n.12 ));
  oai21 \inst$49  (.b(\g$40 ), .c(n38), .a(\n.35 ), .Y(\n.61 ));
  (* keep *) mix6 \inst$58  (.b(\t0[3] ), .f(x5), .O(e1), .c(w_32), .d(\n.28 ), .e(x0[2]), .a(\t0[4] ));
  (* keep *) ao222 \inst$26  (.b(x3), .a(n13), .f(n18), .c(\g$24 ), .d(x1), .e(\n.28 ), .O(n38));
  ao22 u50 (.a(\g$57 ), .c(x2[1]), .O(n62), .d(\t0[0] ), .b(\n.61 ));  // a comment
  nand3 \inst$46  (.c(\n.15 ), .a(t0[3]), .Y(w_58), .b(n45));  // a comment
  nand2 U_34 (.a(n26),
      .Y(e7), .b(t0[0])); /* a comment */
  (* keep *) nor2 u36 (.Z(\g$48 ), .a(\g$40 ), .b(t0[0])); /* a comment */
  andn2 u39 (.a(\n.31 ), .b(x5), .O(w_51));
  (* keep *) mix6 \inst$27  (.O(\g$39 ), .a(w_32), .d(x1), .c(\g$25 ), .b(\n.31 ), .e(\n.30 ), .f(x5));  // a comment
  and4 u22 (.d(x2[1]),
      .b(x3), .c(\g$27 ), .a(x0[0]), .O(\t0[0] ));
  maj3 U_11 (.O(\n.23 ), .c(x6), .b(n18), .a(x2[2]));
  (* keep *) or3 U_45 (.O(\g$57 ), .a(x5), .c(w_32), .b(\g$14 ));
  xnor2 U_38 (.b(\n.21 ), .a(\g$39 ), .O(\g$50 ));
  (* keep *) nand2 u3 (.b(x7), .Y(\n.15 ), .a(x3)); /* a comment */
  assign e3[0:1] = {w_58, \n.61 }; /* a comment */
  (* keep *) nand3 u15 (.c(\n.15 ), .b(\g$24 ), .a(x7), .Y(\g$27 ));  // a comment
  tie1 U_61 (.O(e0)); /* a comment */
  maj3 \inst$42  (.a(n45), .b(t0[3]), .O(w_54), .c(\x2[1] )); /* a comment */
  assign e5 = \g$52 ;
  assign e3[2] = n64;  // a comment
  (* keep *) mux2 \inst$41  (.O(w_53), .a(n42), .b(w_22), .s(e7)); /* a comment */
  oai22 U_21 (.c(\g$25 ), .b(x5), .Y(n33), .a(\n.30 ), .d(x0[2]));
  xor4 \inst$24  (.a(\x2[1] ), .O(\g$36 ), .b(x5), .c(\n.35 ), .d(n26));
  muxb U_28 (.s(x6), .\d[1] (\g$39 ), .\d[0] (\g$24 ), .Z(\g$40 )); /* a comment */
  xor3 U_43 (.a(t0[0]),
      .b(\g$40 ), .c(\n.28 ), .O(e4));  // a comment
  xor3 \inst$12  (.b(x4[2]), .O(\g$24 ), .c(t0[4]), .a(n13));
  xor4 U_55 (.c(\n.23 ), .b(w_22), .a(n43), .d(\g$57 ), .O(\n.67 ));
  (* keep *) and4 U_53 (.c(n62), .O(\n.65 ), .d(\g$27 ), .b(t0[0]), .a(\g$39 ));  // a comment
  and3 \inst$44  (.b(\g$48 ), .a(t0[2]), .O(\g$56 ), .c(w_53));
  aoi21 u17 (.Y(t0[1]), .b(\n.12 ), .c(w_22), .a(\n.15 ));
  aoi21 U_48 (.c(n26), .Y(w_60), .a(t0[4]), .b(\n.12 ));  // a comment
  (* keep *) nor3 \inst$16  (.b(w_22), .c(n26), .a(x5), .Y(\n.28 ));  // a comment
endmodule
