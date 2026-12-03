// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
module top (x0, x1, x2, e0, e1, e2);
  wire n36;
  wire n28;
  wire n71;
  wire n18;
  wire w_24;
  wire n20;  // a comment
  wire n14;
  output [7:5] e0;
  wire signed [0:3] t0;
  wire w_73; /* a comment */
  wire w_83;
  wire w_98; /* a comment */
  wire w_49;  // a comment
  wire w_38;
  input wire [0:7] x0;
  wire w_95;
  output e1;
  wire w_59;
  wire t1;
  input wire x1, x2;
  wire w_58;  // a comment
  wire w_88;
  wire n52;
  wire n56;  // a comment
  output wire signed [1:2] e2; /* a comment */
  f2_2 u78 (.out(w_88), .a(w_78), .b(w_84));
  f3_36 U_44 (.c(w_49), .a(\n.43 ), .O(w_54), .b(\n.47 ));
  f2_2 u81 (.out(\n.91 ),
      .b(\n.90 ), .a(\x0[5] ));  // a comment
  f4_a12c u66 (.B2(\n.74 ),
      .A2(\g$70 ), .A1(\g$72 ), .O(\g$76 ), .B1(x0[1]));
  f2_8 u20 (.Y(\g$30 ), .a(n14), .b(n28));
  f1_1 \inst$31  (.a(w_33), .Y(\n.41 ));  // a comment
  f2_7 \inst$15  (.Y(\n.25 ), .b(w_19), .a(x0[1]));
  f5_5dd961e6 U_7 (.in_2(x2), .out(t1), .in_1(n14), .in_3(\g$15 ), .in_0(n16), .in_4(x0[6]));
  (* keep *) f4_7a04 \inst$49  (.a(n52), .b(w_58), .d(n56), .O(w_59), .c(n27));
  (* keep *) f2_b \inst$18  (.A2(w_19), .A1(n20), .O(n28));
  f2_8 U_83 (.b(\g$10 ), .a(\n.81 ), .Y(\g$93 ));
  (* keep *) f1_2 \inst$63  (.Y(w_73), .A1(\n.61 ));  // a comment
  f2_8 \inst$10  (.Y(n20), .b(\n.11 ), .a(\n.12 )); /* a comment */
  (* keep *) f4_cbd u59 (.A1(x0[2]), .O(\g$69 ), .A2(\n.65 ), .B1(\g$66 ), .B2(t1));  // a comment
  f3_40 U_52 (.b(\g$39 ), .a(\g$55 ), .c(n52), .Y(t0[3]));
  f2_2 \inst$58  (.a(\n.57 ), .out(w_68), .b(\g$66 ));
  (* keep *) f1_1 \inst$0  (.Y(\g$10 ),
      .a(x0[1])); /* a comment */
  f3_3b \inst$29  (.in_0(\n.35 ), .out(\g$39 ), .in_1(n27), .in_2(w_29));
  f5_d7386d6c U_42 (.a(\n.51 ), .d(\n.35 ), .out(n52), .e(\n.44 ), .b(\n.41 ), .c(\n.43 )); /* a comment */
  f4_4a6e u26 (.A1(\n.35 ),
      .B1(n18), .B2(\g$26 ), .Y(n36), .A2(\g$31 ));
  f3_8 \inst$40  (.in_1(\n.41 ), .in_2(w_19), .O(t0[1]), .in_0(\n.44 ));
  f5_2a1be9cd U_3 (.O(w_13), .in_1(x0[5]), .in_0(x0[4]), .in_4(x1), .in_3(\n.11 ), .in_2(x0[2]));
  (* keep *) f4_354f u24 (.in_0(x0[1]), .in_1(w_29), .in_3(w_33), .out(n34), .in_2(\g$31 )); /* a comment */
  (* keep *) f3_79 \inst$69  (.in_1(w_68), .in_2(\g$76 ), .in_0(w_73), .Y(n79)); /* a comment */
  f1_1 u12 (.Y(\n.22 ),
      .a(w_19));  // a comment
  f5_da56bb51 \inst$84  (.B2(\n.91 ), .C1(w_89), .out(e0[5]), .A2(w_84), .B1(\g$87 ), .A1(w_88));
  f3_85 U_54 (.in_2(\n.57 ), .in_1(w_59), .O(w_64), .in_0(n52));
  (* keep *) f2_d u5 (.out(\g$15 ), .A1(x0[5]), .A2(x0[4])); /* a comment */
  f3_23 U_46 (.a(n14),
      .b(n52), .c(\n.25 ), .Y(n56));  // a comment
  (* keep *) f6_b3c5268d9da316a1 u74 (.out(w_84),
      .A1(\g$75 ), .B2(n79), .C2(\n.80 ), .B1(\g$55 ), .C1(n36), .A2(\n.81 )); /* a comment */
  f3_d2 u85 (.in_0(w_82), .Y(w_95), .in_1(\n.90 ), .in_2(\n.85 ));
  f3_36 u21 (.O(\g$31 ),
      .a(w_24), .b(w_23), .c(w_13));
  f3_4e \inst$57  (.A1(\g$66 ), .B1(n28), .O(w_67), .A2(n56));  // a comment
  f1_1 U_13 (.Y(w_23), .a(w_19));
  f2_e u36 (.O(w_46), .a(\n.44 ), .b(\g$37 ));
  f4_91a4 u88 (.B1(e0[5]), .B2(\n.90 ), .A2(\n.96 ), .A1(w_95), .out(w_98));  // a comment
  (* keep *) f1_1 \inst$9  (.Y(w_19), .a(\x0[4] ));  // a comment
  f2_e u56 (.O(\g$66 ), .b(x0[4]), .a(w_64));  // a comment
  f2_9 \inst$75  (.O(\n.85 ), .A2(w_84), .A1(\x0[7] ));
  (* keep *) f6_ccda6559caa538a0 \inst$19  (.in_2(\n.25 ), .in_3(x0[2]), .in_5(n20), .out(w_29), .in_4(t1), .in_1(w_23), .in_0(x0[1]));
  f1_1 \inst$39  (.a(\g$37 ), .Y(w_49));
  f3_9b \inst$1  (.A1(x0[7]), .B1(\g$10 ), .A2(x0[5]), .Y(\n.11 ));
  (* keep *) f4_ecc8 \inst$37  (.in_3(t0[0]), .in_2(\n.25 ), .in_0(\g$39 ), .Y(\n.47 ), .in_1(\n.11 )); /* a comment */
  f1_2 \inst$43  (.A1(w_24),
      .Y(\g$53 ));
  (* keep *) f3_b4 U_32 (.Y(\g$42 ), .in_2(\g$40 ), .in_1(w_33), .in_0(n14));
  (* keep *) f3_b3 U_64 (.in_1(t0[3]), .Y(\n.74 ), .in_2(w_13), .in_0(w_64));
  f3_b6 \inst$48  (.in_1(\g$48 ), .out(w_58), .in_2(\n.51 ), .in_0(t0[1]));
  f3_25 \inst$86  (.c(\n.90 ), .Y(\n.96 ), .a(w_88), .b(t0[2]));
  f5_81d07fba U_61 (.in_3(\n.65 ),
      .in_2(\n.61 ), .in_0(\n.22 ), .in_4(\n.12 ), .O(n71), .in_1(\n.63 ));
  (* keep *) f4_a629 \inst$41  (.Y(\n.51 ), .b(w_49), .c(w_19), .a(\n.44 ), .d(\n.25 ));
  (* keep *) f6_5ca495fa5a91c89b U_4 (.C2(\n.12 ), .B1(x0[2]), .B2(w_13), .C1(\n.11 ), .O(n14), .A2(x2), .A1(x1)); /* a comment */
  f3_4 \inst$23  (.Y(w_33), .in_1(x0[6]), .in_0(x0[3]), .in_2(n28));
  f3_47 \inst$47  (.b(n56), .c(n20), .a(w_38), .O(\n.57 ));
  (* keep *) f1_1 \inst$71  (.a(\n.80 ), .Y(\n.81 )); /* a comment */
  assign e1 = w_86;
  f4_23c1 \inst$25  (.Y(\n.35 ),
      .A1(\n.25 ), .B1(w_33), .B2(w_23), .A2(x1));
  f5_22f1a831 U_8 (.B1(x0[5]), .B2(\x0[2] ), .O(n18), .A2(x0[4]), .A1(\n.11 ), .C1(t1));
  assign {e0[7],
      e0[6]} = {n71, \g$93 };  // a comment
  f4_45ba u62 (.B1(n27), .out(\g$72 ), .A1(w_13), .B2(\g$69 ), .A2(w_68));
  f3_e1 u33 (.in_1(\g$39 ), .in_2(w_29), .in_0(x0[7]), .out(\n.43 ));
  (* keep *) f6_1b6734b25c0c0310 U_80 (.in_0(\g$87 ), .in_4(w_86), .in_3(x0[3]), .in_2(w_84), .Y(\n.90 ), .in_5(\n.81 ), .in_1(x0[6])); /* a comment */
  f3_c6 U_87 (.b(x0[6]),
      .Y(e2[1]), .c(\g$70 ), .a(w_89));
  f3_6b \inst$89  (.b(e0[5]), .a(n14), .out(n99), .c(w_58));
  (* keep *) f3_cd U_2 (.in_2(x1), .in_1(\x0[0] ), .in_0(x0[7]), .out(\n.12 ));  // a comment
  (* keep *) f6_e7c3401562c2d900 \inst$35  (.a(\g$37 ), .d(\n.43 ), .b(\g$40 ), .e(\n.35 ), .O(t0[0]), .c(x2), .f(n36));
  (* keep *) f5_d66f8215 u55 (.in_0(w_59), .in_4(n16), .in_1(w_58), .in_3(\n.57 ), .out(\n.65 ), .in_2(\g$53 ));
  f4_98b7 U_27 (.A2(\g$30 ), .out(\g$37 ), .A1(n34), .B1(w_33), .B2(\g$31 )); /* a comment */
  f4_f287 U_30 (.in_1(w_38), .in_3(n36), .in_2(\g$39 ), .in_0(\n.35 ), .O(\g$40 )); /* a comment */
  f5_575665b U_22 (.in_1(n28), .out(\n.32 ), .in_3(n18), .in_4(w_23), .in_2(x0[2]), .in_0(\g$30 ));
  assign e2[2] = \g$87 ;
  (* keep *) f2_b \inst$65  (.A2(\n.11 ), .O(\g$75 ), .A1(\n.65 )); /* a comment */
  (* keep *) f3_c5 u6 (.Y(n16), .B1(\g$15 ), .A1(w_13), .A2(x2)); /* a comment */
  f2_8 u17 (.Y(n27), .b(\x0[2] ), .a(\n.22 ));  // a comment
  (* keep *) f4_38e5 \inst$70  (.in_0(n71), .in_3(w_73), .in_2(w_68), .out(\n.80 ), .in_1(\g$72 ));
  f3_3b U_76 (.in_0(\g$75 ),
      .in_2(\n.81 ), .out(w_86), .in_1(n79));
  (* keep *) f2_1 U_28 (.A1(x0[5]), .A2(\g$30 ), .O(w_38));
  f2_2 u38 (.out(\g$48 ), .b(x0[4]), .a(\n.43 ));
  f3_8a \inst$50  (.A1(w_58),
      .O(t0[2]), .A2(w_23), .B1(\g$55 ));  // a comment
  (* keep *) f3_89 u68 (.in_0(w_68), .in_2(\n.44 ), .in_1(\n.57 ), .Y(w_78));
  f2_d u53 (.A1(w_58), .out(\n.63 ), .A2(x2)); /* a comment */
  (* keep *) f3_d2 u72 (.in_0(\g$76 ), .Y(w_82), .in_2(n79), .in_1(\n.81 ));
  f3_7d u60 (.a(n27), .c(t0[1]), .b(\n.43 ), .O(\g$70 ));
  f2_b \inst$67  (.O(\g$77 ), .A2(\g$70 ), .A1(x0[5]));  // a comment
  f3_79 u79 (.in_0(\n.85 ), .Y(w_89), .in_2(\n.12 ), .in_1(w_82)); /* a comment */
  f6_3655304321c133c8 u73 (.d(w_29),
      .b(\n.63 ), .O(w_83), .e(w_82), .c(\n.74 ), .f(\g$42 ), .a(\g$75 )); /* a comment */
  f2_9 \inst$11  (.A1(x0[6]), .O(\n.21 ), .A2(n16));
  f2_2 U_51 (.out(\n.61 ), .a(\n.21 ), .b(\g$55 ));
  f2_d u34 (.A1(w_38), .A2(n36), .out(\n.44 )); /* a comment */
  f6_b46f38ff11fe86c4 \inst$77  (.C1(\g$76 ), .A2(\n.80 ), .A1(\n.85 ), .B2(w_82), .out(\g$87 ), .B1(\g$75 ), .C2(\g$69 ));  // a comment
  f4_83ca u16 (.O(\g$26 ), .B2(\n.21 ), .A2(n16), .A1(\n.22 ), .B1(x2));
  f3_ac u82 (.b(\n.85 ), .Y(w_92), .c(w_89), .a(n28));
  (* keep *) f3_76 u45 (.c(\n.11 ), .out(\g$55 ), .a(w_46), .b(\g$53 )); /* a comment */
  f2_7 \inst$14  (.b(\g$10 ), .a(x0[5]), .Y(w_24));  // a comment
endmodule
