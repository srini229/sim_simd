// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
(* top = 1 *)
module miter (x0, x1, e0, e1, e2, e3);
  wire w_45;
  wire w_64;
  wire n56;  // a comment
  output e0, e1; /* a comment */
  wire w_84;
  output wire e2;
  wire n12;
  wire w_49;  // a comment
  wire w_44;
  wire n57;  // a comment
  wire w_58;
  wire n47;
  wire w_20;
  wire n15;
  wire w_67;
  wire n38;  // a comment
  wire n42;
  wire w_74;
  input [7:0] x1;
  wire n73;  // a comment
  wire n53;  // a comment
  wire [1:10] t0;
  wire n83;
  output signed [2:0] e3;
  wire n50;
  wire w_36;  // a comment
  input signed [0:2] x0;
  xor4 \inst$60  (.d(w_64), .O(n71), .a(e1), .c(w_62), .b(w_22));
  andn2 \inst$7  (.O(w_18), .b(x1[3]), .a(t0[2]));  // a comment
  (* keep *) xnor2 u11 (.a(t0[4]), .O(w_22), .b(n15));  // a comment
  or2 U_38 (.a(w_40), .b(\g$34 ), .O(w_49));  // a comment
  nor3 u6 (.c(x1[2]), .b(t0[1]), .Y(t0[4]), .a(x0[2]));
  (* keep *) xor3 u32 (.c(n35), .b(n38), .O(\g$43 ), .a(w_40));
  (* keep *) or4 U_54 (.a(w_58), .b(t0[7]), .O(t0[10]), .d(t0[9]), .c(n53)); /* a comment */
  (* keep *) nor3 \inst$47  (.Y(w_58), .a(\g$48 ), .b(n51), .c(\g$52 ));
  xor3 U_68 (.a(n47), .O(\n.79 ), .c(w_67), .b(\n.75 ));
  (* keep *) aoi21 U_49 (.Y(n60), .c(n57), .b(w_58), .a(\g$52 ));  // a comment
  xor4 \inst$19  (.d(t0[5]),
      .c(w_20), .b(x0[1]), .a(w_22), .O(\n.30 ));  // a comment
  xor4 \inst$12  (.d(x0[1]), .b(t0[1]), .O(\g$23 ), .a(w_22), .c(\x0[2] ));
  ao22 U_2 (.c(n12), .d(x1[6]), .a(x0[1]), .b(x1[7]), .O(t0[2]));
  or2 U_51 (.b(x0[2]), .a(n60), .O(w_62));
  or4 U_45 (.a(n53), .c(w_44), .d(w_20), .b(t0[9]), .O(n56)); /* a comment */
  nand3 U_42 (.Y(n53), .a(x1[5]), .c(\g$48 ), .b(\g$43 )); /* a comment */
  buf U_56 (.a(n60), .Y(w_67)); /* a comment */
  oai22 u39 (.a(t0[1]), .d(\g$43 ), .c(w_40), .b(w_45), .Y(n50));
  mux2 \inst$1  (.s(x1[3]), .a(x1[7]), .b(x1[1]), .O(n12));
  tie1 u46 (.O(n57)); /* a comment */
  nand2 \inst$35  (.a(\g$34 ), .Y(\n.46 ), .b(n35));
  aoi21 u41 (.b(\g$48 ), .c(\x1[5] ), .Y(\g$52 ), .a(n47));
  or4 U_20 (.b(\x1[0] ), .c(t0[7]), .d(n26), .a(\g$23 ), .O(\n.31 ));
  or4 u67 (.d(\n.69 ), .c(n73), .b(w_67), .O(\g$78 ), .a(n68));
  and4 U_33 (.b(w_18), .O(w_44), .d(n42), .c(t0[6]), .a(n38)); /* a comment */
  nor3 U_4 (.b(x1[1]), .a(t0[2]), .c(\x1[3] ), .Y(n15));
  muxb U_17 (.\d[0] (t0[3]), .s(\g$19 ), .Z(\t0[7] ), .\d[1] (1'b0));
  xnor2 u53 (.a(t0[9]), .b(\g$61 ), .O(w_64));
  assign \g$39  = 1'b1;
  nand2 u30 (.a(w_29), .Y(n41), .b(t0[8])); /* a comment */
  and4 \inst$64  (.a(\g$63 ), .O(\n.75 ), .d(\n.16 ), .b(n68), .c(x1[6])); /* a comment */
  oai22 u9 (.d(t0[4]),
      .a(w_18), .b(t0[1]), .c(\g$19 ), .Y(w_20));
  ao22 u21 (.c(1'b0), .b(n26), .d(t0[3]), .a(w_22), .O(\g$32 ));
  mux4 u58 (.d(n60), .s1(x1[7]), .a(n68), .s0(\g$66 ), .c(\g$61 ), .b(\g$52 ), .O(\n.69 ));
  (* keep *) and2 u37 (.b(w_20), .O(\g$48 ), .a(w_37));
  tie0 u10 (.O(\t0[5] ));
  (* keep *) or3 \inst$27  (.b(w_29), .O(n38), .c(\g$34 ), .a(x1[3])); /* a comment */
  andn2 u44 (.O(\n.55 ), .a(n51), .b(n53));
  assign e0 = n83; /* a comment */
  buf u72 (.Y(n83), .a(\t0[7] ));  // a comment
  oai21 U_55 (.c(w_45),
      .a(\n.31 ), .Y(\g$66 ), .b(\g$61 ));
  oai21 \inst$0  (.c(x1[3]), .Y(t0[1]), .b(x0[1]), .a(x1[0]));
  inv U_16 (.O(\g$27 ), .a(t0[4]));  // a comment
  assign e3[2:0] = {n68, \n.79 , n68};
  maj3 U_70 (.a(n53), .c(n73), .O(\n.81 ), .b(\g$78 ));  // a comment
  nor2 u18 (.a(t0[5]), .b(w_22), .Z(w_29));
  muxb \inst$48  (.Z(\n.59 ), .\d[1] (w_49), .\d[0] (x1[1]), .s(n57));
  nand3 U_65 (.Y(\n.76 ), .c(w_67), .b(e1), .a(\n.31 ));
  mux4 \inst$25  (.s1(t0[7]), .s0(\n.31 ), .d(\n.16 ), .b(t0[6]), .O(w_36), .c(x1[2]), .a(\g$32 ));
  orn2 u8 (.a(n12), .b(\t0[2] ), .O(\g$19 )); /* a comment */
  oai21 U_13 (.Y(t0[6]), .a(w_18), .b(n12), .c(t0[5]));
  muxb u3 (.Z(t0[3]), .\d[1] (x0[1]), .s(t0[1]), .\d[0] (x1[6]));
  assign e2 = t0[1];
  (* keep *) nor3 u15 (.a(\g$23 ), .b(\t0[4] ), .Y(n26), .c(w_18));  // a comment
  and4 u31 (.d(n35), .b(\g$34 ), .c(n38), .a(\n.31 ), .O(n42));  // a comment
  nand3 \inst$5  (.Y(\n.16 ), .a(t0[3]), .b(x1[6]), .c(\x1[3] )); /* a comment */
  andn2 u50 (.b(\n.59 ), .O(\g$61 ), .a(n57)); /* a comment */
  andn2 \inst$71  (.O(\g$82 ), .b(\n.16 ), .a(t0[1]));
  inv U_43 (.O(t0[9]), .a(n42));  // a comment
  (* keep *) buf \inst$22  (.a(t0[4]), .Y(t0[8]));  // a comment
  and3 \inst$59  (.b(w_67), .O(e1), .a(w_64), .c(t0[6]));
  buf u26 (.a(t0[7]), .Y(w_37)); /* a comment */
  (* keep *) andn2 u73 (.O(w_84), .a(\n.77 ), .b(n47)); /* a comment */
  (* keep *) aoi21 U_63 (.a(w_62), .c(\g$66 ), .Y(w_74), .b(w_40));
  (* keep *) andn2 \inst$34  (.a(t0[8]), .b(\g$43 ), .O(w_45));
  oai22 \inst$62  (.d(w_64), .Y(n73), .c(e1), .a(\t0[10] ), .b(w_67)); /* a comment */
  mux4 U_40 (.a(w_49), .O(n51), .b(x0[0]), .c(\g$48 ), .s1(\n.46 ), .s0(x1[0]), .d(n15));  // a comment
  (* keep *) ao222 U_23 (.c(n26), .d(x1[6]), .b(\g$23 ), .O(\g$34 ), .f(t0[6]), .e(x0[2]), .a(x1[3]));
  nand2 u52 (.a(x1[0]), .b(\n.55 ), .Y(\g$63 ));
  buf \inst$36  (.Y(n47), .a(\n.46 ));  // a comment
  (* keep *) or3 U_24 (.b(\n.30 ), .a(t0[6]), .c(\n.31 ), .O(n35));  // a comment
  nand3 \inst$57  (.a(w_67), .b(n60), .c(n47), .Y(n68));  // a comment
  and4 u29 (.O(w_40), .b(w_36), .c(t0[8]), .a(\g$39 ), .d(\n.31 )); /* a comment */
  nor3 \inst$66  (.c(n71), .Y(\n.77 ), .b(\n.76 ), .a(n73)); /* a comment */
  mux4 u61 (.s0(t0[7]), .c(n60), .b(\n.69 ), .d(x1[0]), .O(\n.72 ), .a(\g$48 ), .s1(w_62));  // a comment
endmodule
