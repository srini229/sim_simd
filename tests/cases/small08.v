// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
(* top = 1 *)
module top (x0, x1, x2, x3, x4, x5, e0, e1, e2, e3, e4);
  wire w_30;
  input signed [1:0] x5;
  wire w_42;  // a comment
  wire [0:3] t2;
  wire t1;  // a comment
  wire w_51; /* a comment */
  wire [4:1] t0;
  output wire e0, e1, e2;
  wire n61; /* a comment */
  wire w_12; /* a comment */
  wire n60;
  wire w_44;
  output wire [1:0] e3;
  output wire [5:5] e4; /* a comment */
  wire w_15;
  input [5:6] x4;
  wire w_43; /* a comment */
  wire n17;
  input wire x3; /* a comment */
  wire n20;
  wire n13;  // a comment
  input wire x0, x1, x2;
  nor2 U_16 (.Z(n24), .a(n17), .b(\g$22 ));
  (* keep *) or2 U_46 (.a(w_44), .b(w_43), .O(\g$54 ));
  (* keep *) muxb \inst$44  (.Z(e3[0]), .s(w_43), .\d[0] (t0[2]), .\d[1] (\n.10 ));  // a comment
  orn2 u18 (.O(n26), .b(x1), .a(x0));
  and2 u50 (.O(e3[1]), .b(\n.53 ), .a(e0)); /* a comment */
  and2 \inst$39  (.O(\g$47 ), .a(n17), .b(\n.46 ));
  (* keep *) aoi22 U_54 (.b(x1), .a(\g$47 ), .c(t0[3]), .d(\g$28 ), .Y(\g$62 )); /* a comment */
  mix6 \inst$1  (.f(x0), .a(\x4[5] ), .c(x1), .O(\g$9 ), .b(x3), .e(x5[0]), .d(\g$8 ));
  orn2 \inst$41  (.O(\g$49 ), .a(w_39), .b(w_43));
  (* keep *) or2 \inst$40  (.a(\g$22 ), .b(\n.10 ), .O(\n.48 ));
  (* keep *) maj3 U_3 (.O(w_11), .a(\g$8 ), .c(x1), .b(\n.10 ));
  (* keep *) nor2 U_11 (.Z(t2[1]), .b(w_12), .a(\x4[5] ));  // a comment
  maj3 u7 (.c(w_11), .a(x5[0]), .O(w_15), .b(\g$9 )); /* a comment */
  assign e2 = \g$54 ;
  nor2 \inst$34  (.Z(w_42), .b(n41), .a(\n.40 ));
  or3 u25 (.O(\g$33 ), .a(\t0[4] ), .c(x0), .b(\g$25 )); /* a comment */
  nand3 U_30 (.a(w_12),
      .Y(\g$38 ), .c(w_30), .b(w_37));
  xor2 U_22 (.O(w_30), .a(n26), .b(\g$18 )); /* a comment */
  maj3 \inst$47  (.c(\n.50 ), .a(\g$33 ), .O(\g$55 ), .b(t0[1]));
  xor4 \inst$29  (.O(w_37), .a(t0[1]), .c(x4[6]), .d(t0[3]), .b(e4[5])); /* a comment */
  ao222 u43 (.c(\n.45 ), .f(w_39), .b(w_42), .a(\n.48 ), .O(w_51), .d(t2[1]), .e(\g$47 ));
  ao22 U_2 (.d(x4[5]), .b(\g$8 ), .a(\g$9 ), .O(\n.10 ), .c(\x4[6] ));
  assign e1 = w_51; /* a comment */
  aoi21 u55 (.b(t0[4]), .c(\g$9 ), .a(\g$18 ), .Y(\g$63 ));  // a comment
  (* keep *) oai22 u49 (.d(w_51), .a(x5[1]), .Y(\n.57 ), .b(\n.46 ), .c(\n.53 ));
  xnor2 u15 (.b(n17), .O(t2[3]), .a(\g$18 )); /* a comment */
  nor3 \inst$31  (.b(w_37), .a(\g$28 ), .Y(w_39), .c(w_30));  // a comment
  and2 U_52 (.b(w_30), .O(n60), .a(\n.59 )); /* a comment */
  tie1 u45 (.O(\n.53 )); /* a comment */
  mux4 \inst$36  (.b(\n.40 ), .a(\g$38 ), .d(x5[0]), .O(w_44), .s1(t0[1]), .s0(\g$33 ), .c(n26));
  (* keep *) or2 \inst$27  (.a(t2[3]), .b(t2[0]), .O(t0[1])); /* a comment */
  tie0 U_4 (.O(w_12));  // a comment
  (* keep *) mix6 \inst$37  (.d(\n.40 ), .c(w_43), .O(\n.45 ), .e(w_42), .a(\t2[3] ), .f(w_39), .b(\g$33 ));
  aoi22 U_51 (.d(\g$28 ), .c(\n.48 ), .b(e3[0]), .Y(\n.59 ), .a(e3[1])); /* a comment */
  (* keep *) xor2 U_6 (.a(\g$8 ),
      .b(x4[5]), .O(\n.14 ));
  ao222 u48 (.f(\g$47 ), .e(\n.53 ), .c(w_51), .O(e0), .d(w_44), .b(t2[1]), .a(t1));  // a comment
  or3 \inst$24  (.a(n26), .O(\t0[3] ), .b(n31), .c(\g$9 ));  // a comment
  assign \g$22  = 1'b0;  // a comment
  (* keep *) and2 U_8 (.a(x0), .b(x5[0]), .O(t2[0])); /* a comment */
  mux4 U_19 (.c(w_15), .O(t1), .d(\g$22 ), .s0(n20), .b(t2[3]), .s1(\t2[2] ), .a(n17));
  mux2 \inst$26  (.b(t1), .a(w_11), .s(n31), .O(t0[2]));
  (* keep *) ao222 U_53 (.c(\n.50 ), .O(n61), .e(\g$55 ), .f(t2[3]), .b(\g$54 ), .a(\g$33 ), .d(n13));
  aoi22 u20 (.c(t2[0]), .Y(\g$28 ), .b(n26), .a(t1), .d(\g$18 ));  // a comment
  xnor2 U_32 (.a(\g$33 ), .b(w_39), .O(\n.40 ));
  (* keep *) buf U_10 (.a(x5[0]), .Y(\g$18 ));
  oai22 u5 (.Y(n13),
      .d(x4[6]), .c(w_12), .b(\g$9 ), .a(x5[1]));
  nand3 u23 (.Y(n31), .c(n26), .b(n24), .a(x2));
  oai21 U_21 (.a(\n.14 ), .b(t2[3]), .Y(t0[4]), .c(t2[2]));
  andn2 \inst$0  (.b(x0), .a(x1), .O(\g$8 ));
  (* keep *) aoi22 \inst$33  (.d(w_39), .c(n20), .b(t0[1]), .Y(n41), .a(t2[1])); /* a comment */
  nor2 \inst$13  (.Z(t2[2]), .a(w_11), .b(w_12));
  (* keep *) nand3 \inst$9  (.a(\n.10 ), .Y(n17), .b(\g$9 ), .c(\n.14 ));
  nand2 \inst$42  (.b(w_39), .a(w_42), .Y(\n.50 ));
  ao22 \inst$35  (.c(\g$38 ), .O(w_43), .d(\g$25 ), .a(t0[2]), .b(\g$8 ));
  ao22 U_38 (.a(n20), .c(n41), .O(\n.46 ), .b(e4[5]), .d(w_42));
  and2 \inst$17  (.b(\g$22 ),
      .O(\g$25 ), .a(\n.10 )); /* a comment */
  ao222 \inst$12  (.O(n20),
      .c(x0), .a(w_11), .f(x4[6]), .e(x1), .b(\g$18 ), .d(\g$9 ));
  mux2 \inst$28  (.b(t0[2]), .s(n20), .O(e4[5]), .a(t1));
endmodule
