// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
module \case$1  (x0, x1, x2, x3, x4, x5, x6, x7, x8, e0, e1, e2, e3);
  output e0, e1, e2;
  wire w_53;
  wire n11;
  wire w_55; /* a comment */
  input wire [1:2] x3; /* a comment */
  input wire signed [2:1] x5;  // a comment
  wire [2:0] t2; /* a comment */
  input x4; /* a comment */
  wire n72;
  input [2:0] x1;  // a comment
  wire w_86; /* a comment */
  wire w_61;
  wire w_34;
  wire n20; /* a comment */
  wire n46;  // a comment
  wire w_64;
  input x0;
  wire w_69;  // a comment
  wire w_74;
  wire [0:0] t1;
  input x2;  // a comment
  wire n28;  // a comment
  input wire x6, x7, x8;
  wire n40;
  wire w_13;
  wire w_59;
  wire w_24;
  wire n22;
  wire t0;  // a comment
  wire w_81; /* a comment */
  output [0:1] e3;  // a comment
  wire n78;  // a comment
  wire n77;  // a comment
  wire w_89;  // a comment
  and2 \inst$27  (.O(\n.37 ), .b(\g$29 ), .a(\n.30 ));  // a comment
  inv U_39 (.O(n49), .a(\g$41 ));
  or2 U_62 (.b(\n.12 ),
      .a(n28), .O(n72));
  (* keep *) orn2 u5 (.b(x3[1]), .a(n11), .O(n15));
  muxb \inst$72  (.s(x7), .\d[1] (\n.76 ), .Z(\n.82 ), .\d[0] (\g$73 ));
  (* keep *) muxb \inst$77  (.\d[1] (n50), .Z(n87), .s(\g$75 ), .\d[0] (w_86));  // a comment
  and4 \inst$4  (.O(\n.14 ), .d(x0), .b(x5[1]), .a(n11), .c(w_13));
  (* keep *) andn2 \inst$0  (.O(\n.10 ), .a(x5[1]), .b(x3[1]));
  (* keep *) andn2 \inst$20  (.b(w_24), .a(t2[0]), .O(\n.30 ));
  mux4 \inst$28  (.s0(n15), .d(x1[2]), .c(n35), .b(\n.32 ), .O(\g$38 ), .a(\n.33 ), .s1(x4));
  buf U_73 (.a(n77), .Y(w_83)); /* a comment */
  ao222 u41 (.e(\n.48 ), .O(\g$51 ), .c(x1[0]), .f(\n.39 ), .a(n50), .b(\g$41 ), .d(\g$43 ));
  nor2 \inst$55  (.Z(n65), .a(x6), .b(w_59));
  oai22 \inst$13  (.Y(\n.23 ), .a(n22), .b(n15), .d(\g$16 ), .c(n20));  // a comment
  xor2 \inst$12  (.a(n20), .b(t2[0]), .O(n22));
  mix6 \inst$24  (.c(\t1[0] ), .a(\g$27 ), .e(\n.23 ), .d(n22), .b(w_13), .O(w_34), .f(\g$29 ));
  xnor2 \inst$18  (.a(x3[2]), .O(n28), .b(\n.12 ));
  (* keep *) or4 \inst$54  (.b(n49), .O(w_64), .a(\g$54 ), .c(n40), .d(\g$52 ));
  nand3 U_2 (.Y(\n.12 ), .c(\n.10 ), .b(x6), .a(x3[1]));
  (* keep *) or3 \inst$22  (.c(\g$27 ), .a(n20), .O(\n.32 ), .b(t2[1]));
  or3 U_6 (.a(x3[1]), .c(\n.12 ), .b(x6), .O(\g$16 ));  // a comment
  and2 u61 (.b(\n.32 ), .a(n60), .O(\n.71 ));
  xor4 \inst$67  (.O(n77), .d(x1[2]), .b(\n.76 ), .a(\n.68 ), .c(\g$67 ));  // a comment
  (* keep *) aoi22 \inst$44  (.d(x6),
      .Y(\g$54 ), .c(n50), .b(\n.48 ), .a(1'b0));  // a comment
  or2 U_17 (.a(\n.23 ), .O(\g$27 ), .b(n22));
  xor4 \inst$71  (.O(w_81), .b(n77), .c(n65), .a(\n.76 ), .d(t2[2]));
  assign {e3[0], e3[1]} = {\g$75 , \g$75 }; /* a comment */
  maj3 \inst$45  (.a(\g$29 ), .c(\n.48 ), .b(w_53), .O(w_55));  // a comment
  aoi22 U_47 (.Y(\g$57 ), .c(w_24), .a(w_56), .b(\g$52 ), .d(\g$54 )); /* a comment */
  orn2 \inst$53  (.O(n63), .a(w_61), .b(x7)); /* a comment */
  maj3 U_30 (.b(\n.39 ), .O(n40), .a(n28), .c(\g$29 ));  // a comment
  (* keep *) mux2 \inst$26  (.O(t0),
      .s(\n.32 ), .a(x2), .b(x3[2]));
  nor2 \inst$11  (.Z(\t2[0] ), .b(n11), .a(x3[1]));
  ao222 u65 (.e(w_69),
      .d(w_34), .b(\n.62 ), .O(\g$75 ), .c(w_64), .f(x2), .a(n63));  // a comment
  (* keep *) muxb \inst$64  (.\d[0] (w_69), .s(\n.68 ), .\d[1] (\g$67 ), .Z(w_74));
  oai21 u14 (.c(n22), .b(n15), .a(\n.10 ), .Y(w_24));
  xnor2 \inst$58  (.O(\n.68 ), .b(w_53), .a(n65));
  inv \inst$9  (.O(t2[1]), .a(x1[0]));
  assign e1 = w_89;  // a comment
  assign e2 = n78; /* a comment */
  xor4 U_33 (.a(\n.32 ), .c(n35), .d(\n.33 ), .b(\n.37 ), .O(\g$43 ));
  xnor2 \inst$36  (.b(\g$41 ), .a(\n.23 ), .O(n46)); /* a comment */
  (* keep *) mix6 \inst$57  (.b(w_64), .c(n63), .e(w_61), .f(w_59), .d(n22), .a(w_56), .O(\g$67 ));  // a comment
  (* keep *) and2 U_40 (.b(n49), .O(n50), .a(t1[0]));  // a comment
  ao22 U_29 (.b(\n.23 ), .d(n28), .a(n35), .O(\n.39 ), .c(\t1[0] ));
  xor3 u78 (.O(\g$88 ), .b(w_83), .a(w_64), .c(\g$84 ));  // a comment
  oai21 u25 (.a(\g$27 ), .b(\t1[0] ), .Y(n35), .c(\n.23 ));  // a comment
  and4 U_51 (.a(w_55), .b(n60), .O(w_61), .d(\g$51 ), .c(w_53));
  or4 u75 (.a(\g$51 ), .b(n20), .O(\g$85 ), .d(\n.82 ), .c(\n.76 ));
  aoi21 \inst$23  (.c(x3[2]), .Y(\n.33 ), .b(\g$27 ), .a(t2[0])); /* a comment */
  xor2 U_21 (.a(w_13), .O(t1[0]), .b(\n.25 )); /* a comment */
  mux2 u49 (.a(\g$43 ),
      .s(\n.48 ), .b(w_56), .O(w_59)); /* a comment */
  assign e0 = \g$75 ;
  (* keep *) or4 U_46 (.c(\g$38 ), .O(w_56), .d(\g$52 ), .b(x3[1]), .a(\n.48 ));
  (* keep *) nor3 U_79 (.Y(w_89), .c(\n.30 ), .b(\g$84 ), .a(x1[0]));  // a comment
  aoi21 u52 (.Y(\n.62 ), .a(\g$54 ), .c(\g$58 ), .b(\n.33 ));
  mux4 u16 (.s1(\n.14 ),
      .s0(\n.10 ), .d(t2[1]), .O(\g$26 ), .c(n15), .b(t2[2]), .a(\g$16 ));
  oai21 U_56 (.b(\g$52 ), .Y(\n.66 ), .c(\n.62 ), .a(n22));
  (* keep *) and4 \inst$38  (.O(\n.48 ),
      .d(\n.37 ), .c(n44), .a(\n.39 ), .b(t0)); /* a comment */
  mux2 U_31 (.b(t2[2]), .a(\n.39 ), .O(\g$41 ), .s(\g$27 ));
  or3 U_34 (.a(n40), .b(t0), .O(n44), .c(n35));
  nand2 \inst$3  (.b(x0), .a(\n.10 ), .Y(w_13));
  buf U_74 (.Y(\g$84 ), .a(w_24));
  xnor2 u7 (.a(x3[1]), .b(x0), .O(\n.17 ));
  xnor2 u10 (.b(\x3[1] ), .a(t2[1]), .O(n20));
  and2 U_50 (.b(\n.48 ), .O(n60), .a(w_59));
  nand3 U_48 (.c(n50),
      .b(w_53), .a(\n.32 ), .Y(\g$58 ));
  orn2 \inst$60  (.a(w_69), .O(n70), .b(\n.68 ));
  nand2 \inst$63  (.b(n72), .a(n70), .Y(\g$73 )); /* a comment */
  and3 U_37 (.a(1'b0), .c(\g$41 ), .b(\g$43 ), .O(n47));
  assign w_69 = 1'b0;
  and2 \inst$8  (.a(\g$16 ),
      .b(\n.12 ), .O(t2[2]));
  xor3 \inst$76  (.b(\g$84 ), .a(\n.80 ), .c(n72), .O(w_86));
  inv \inst$43  (.O(w_53), .a(n46));
  or4 u42 (.a(n44), .c(n15), .O(\g$52 ), .d(\n.48 ), .b(n40));
  nor3 \inst$19  (.b(x3[1]), .c(n20), .a(x7), .Y(\g$29 ));
  aoi21 u15 (.Y(\n.25 ), .b(\t2[1] ), .c(\n.17 ), .a(\g$16 ));
  and3 u70 (.O(\n.80 ), .b(w_74), .a(w_69), .c(n77));
  (* keep *) mix6 u1 (.c(\x3[2] ),
      .f(x4), .a(x0), .b(\x5[1] ), .d(x1[0]), .O(n11), .e(x6));  // a comment
  aoi22 \inst$66  (.Y(\n.76 ), .c(\x5[1] ), .a(\g$67 ), .d(w_69), .b(n70));
  mux4 \inst$68  (.O(n78),
      .c(n50), .a(w_69), .d(\g$43 ), .s0(\n.62 ), .b(\n.48 ), .s1(w_55));
endmodule
