// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
module \case$1  (x0, x1, x2, e0, e1);
  wire n45;  // a comment
  wire w_26;
  output wire signed [2:0] e0;
  wire n25;
  wire n36;  // a comment
  wire w_19;
  wire n13; /* a comment */
  output wire signed [2:0] e1;
  input [2:1] x1;
  wire [0:6] t1;
  wire n11;
  wire n58;
  input signed [5:0] x2; /* a comment */
  wire w_60;
  wire n15;
  wire n23;
  wire w_63;
  wire n59;
  wire n47; /* a comment */
  wire w_18;
  wire w_46;  // a comment
  wire [2:1] t0;
  wire n21;
  input wire [0:0] x0;
  wire n16; /* a comment */
  wire w_44; /* a comment */
  andn2 U_51 (.O(w_60), .b(x2[5]), .a(w_49)); /* a comment */
  (* keep *) tie1 u26 (.O(n35));  // a comment
  buf u17 (.Y(w_26), .a(w_19));  // a comment
  oai21 u38 (.Y(n47), .b(\n.43 ), .a(x2[5]), .c(w_44));  // a comment
  inv \inst$20  (.a(\n.14 ),
      .O(\g$29 )); /* a comment */
  (* keep *) and2 u60 (.b(t1[1]), .O(e1[1]), .a(n58));  // a comment
  (* keep *) or2 U_33 (.a(\t0[2] ), .b(1'b0), .O(\g$42 ));
  assign e0[0] = n58;
  mux2 u1 (.b(x1[2]), .a(\x2[1] ), .s(x2[5]), .O(t1[1])); /* a comment */
  or4 \inst$49  (.O(n58),
      .c(\g$38 ), .b(n35), .a(w_49), .d(\n.53 ));
  mux4 u9 (.b(x2[0]),
      .d(x2[3]), .a(w_17), .s1(\n.14 ), .O(w_18), .s0(\t1[1] ), .c(t1[2]));
  aoi22 \inst$42  (.Y(\n.51 ),
      .d(\g$42 ), .b(x2[4]), .a(t0[1]), .c(\n.40 ));
  (* keep *) nand3 U_61 (.b(w_60), .Y(e0[1]), .c(\n.65 ), .a(\g$62 ));
  nand3 U_48 (.a(n45),
      .Y(\g$57 ), .c(1'b1), .b(t1[0]));
  muxb U_11 (.\d[1] (w_19), .\d[0] (\t1[2] ), .Z(t1[3]), .s(w_18));
  muxb u34 (.\d[1] (\t0[1] ), .\d[0] (\n.40 ), .s(1'b0), .Z(\n.43 ));  // a comment
  aoi22 u52 (.d(\g$55 ), .a(1'b1), .c(\t1[5] ), .Y(n61), .b(x1[2]));  // a comment
  buf u29 (.a(n16), .Y(\g$38 )); /* a comment */
  inv u2 (.a(x2[4]), .O(n11));
  orn2 \inst$43  (.a(w_44), .O(e0[2]), .b(w_49));
  mix6 \inst$24  (.c(n11), .a(\n.14 ), .f(w_17), .d(n25), .O(\t0[2] ), .b(\n.24 ), .e(n23));
  muxb u36 (.\d[0] (1'b0), .Z(n45), .\d[1] (\n.43 ), .s(1'b0)); /* a comment */
  or3 U_35 (.b(t1[6]), .c(n16), .a(n36), .O(w_44));  // a comment
  (* keep *) andn2 \inst$7  (.a(\n.14 ), .O(n16), .b(\t1[0] ));  // a comment
  (* keep *) muxb u58 (.s(n59), .\d[0] (x1[1]), .\d[1] (\g$55 ), .Z(w_67)); /* a comment */
  oai21 u3 (.Y(t1[2]), .b(n11), .c(x2[3]), .a(x2[2]));
  (* keep *) or4 \inst$27  (.a(n15), .O(n36), .b(t1[2]), .d(n30), .c(t1[0]));  // a comment
  oai21 \inst$12  (.b(t1[1]), .Y(n21), .a(n13), .c(x0[0]));
  and3 u55 (.c(w_63), .O(n64), .b(w_19), .a(\n.56 ));  // a comment
  xor4 U_19 (.O(\n.28 ), .d(w_19), .c(x2[0]), .b(\n.24 ), .a(n27));
  orn2 \inst$8  (.b(x1[1]), .O(w_17), .a(n13));  // a comment
  andn2 U_13 (.a(n15),
      .b(n16), .O(t1[4]));  // a comment
  aoi21 U_18 (.c(w_26),
      .a(w_18), .Y(n27), .b(n16));
  ao22 U_4 (.c(t1[1]), .a(t1[0]), .O(n13), .b(x2[3]), .d(x2[1]));
  (* keep *) ao22 u50 (.d(\g$57 ), .b(w_49), .a(\n.53 ), .O(n59), .c(n58));
  maj3 \inst$10  (.a(\x1[2] ), .O(w_19), .c(x1[1]), .b(t1[1]));
  assign \e1[2]  = n64;
  aoi21 u40 (.c(\n.40 ), .b(\g$38 ), .a(n47), .Y(w_49));
  (* keep *) or4 U_16 (.b(w_17), .O(n25), .d(\n.14 ), .a(n16), .c(x1[1]));
  or4 U_47 (.O(\n.56 ), .b(1'b1), .d(1'b1), .c(w_49), .a(w_44));  // a comment
  xor3 u54 (.O(w_63), .b(\g$62 ), .a(\n.14 ), .c(\g$55 ));
  aoi21 U_59 (.b(w_63), .a(w_67), .c(\g$57 ), .Y(\g$68 ));
  (* keep *) aoi22 U_31 (.a(n30), .c(t1[6]), .Y(\n.40 ), .d(\g$38 ), .b(t1[5]));  // a comment
  muxb U_14 (.\d[1] (w_19), .Z(n23), .\d[0] (\n.14 ), .s(n11));  // a comment
  and3 U_46 (.O(\g$55 ),
      .b(w_46), .c(w_18), .a(w_44));
  nor2 U_53 (.a(\g$38 ), .b(\t1[6] ), .Z(\g$62 ));  // a comment
  andn2 \inst$32  (.O(\t0[1] ), .a(1'b0), .b(1'b0));  // a comment
  xnor2 \inst$39  (.a(1'b0), .O(\g$48 ), .b(t1[2]));
  (* keep *) and4 u23 (.d(\n.28 ), .b(n21), .c(t1[3]), .O(t1[6]), .a(n27));  // a comment
  aoi21 U_0 (.Y(t1[0]), .a(x2[3]), .c(x0[0]), .b(x2[5]));
  (* keep *) and3 \inst$57  (.O(\n.66 ), .a(\n.56 ), .c(n59), .b(\g$62 ));
  (* keep *) inv U_6 (.a(x2[5]), .O(n15));
  xnor2 \inst$5  (.a(t1[0]), .b(x1[1]), .O(\n.14 ));
  xor2 U_44 (.b(\g$29 ), .a(\g$48 ), .O(\n.53 ));
  mux4 \inst$37  (.s0(1'b0), .O(w_46), .d(t0[1]), .a(w_44), .c(n35), .b(\g$38 ), .s1(\n.40 ));
  andn2 U_22 (.a(w_19), .b(t1[3]), .O(t1[5]));
  aoi21 U_15 (.Y(\n.24 ), .b(t1[3]), .c(x2[3]), .a(n16)); /* a comment */
  assign e1[0] = n58;  // a comment
  and2 u56 (.a(n23), .O(\n.65 ), .b(\n.56 ));
  aoi22 u21 (.d(t1[1]), .Y(n30), .c(\g$29 ), .b(t1[3]), .a(w_19));
endmodule
