// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
module top (x0, x1, e0, e1, e2);
  wire n49;  // a comment
  wire n7;
  output signed [3:0] e0;
  wire n43;
  wire w_37; /* a comment */
  wire t0;  // a comment
  wire n21;  // a comment
  input [4:1] x1;  // a comment
  wire n17; /* a comment */
  output wire e1;
  wire w_26;
  wire w_22;
  wire n40; /* a comment */
  input signed [1:0] x0; /* a comment */
  output wire e2;
  wire [1:2] t1; /* a comment */
  wire [12:5] t2; /* a comment */
  nand3 \inst$34  (.b(t1[2]), .Y(n40), .c(\n.30 ), .a(x1[2]));
  inv \inst$13  (.a(t2[10]), .O(\n.19 ));  // a comment
  oai22 u8 (.Y(t2[10]), .a(\g$6 ), .b(x0[0]), .c(t2[11]), .d(x1[4]));
  and3 \inst$27  (.O(w_33), .c(w_26), .b(\t2[6] ), .a(n17));
  assign e0[1] = w_33;
  (* keep *) and3 U_16 (.O(w_22), .c(x0[0]), .a(\g$8 ), .b(1'b0));
  buf \inst$38  (.a(t1[2]), .Y(w_44));  // a comment
  oai21 \inst$25  (.c(n7), .Y(\n.31 ), .b(n21), .a(t2[7]));
  buf u10 (.Y(w_16), .a(t2[11])); /* a comment */
  nor3 \inst$41  (.a(\g$46 ), .b(t0), .c(w_45), .Y(n47));
  nor2 u21 (.b(w_22), .Z(t2[8]), .a(w_25)); /* a comment */
  aoi21 \inst$28  (.b(1'b0), .Y(\g$34 ), .a(w_22), .c(t2[10]));
  (* keep *) or4 u31 (.c(t2[8]), .a(w_33), .b(t1[1]), .d(\x1[4] ), .O(w_37));  // a comment
  (* keep *) maj3 \inst$4  (.a(x1[3]), .b(x0[1]), .O(t2[12]), .c(n7));  // a comment
  (* keep *) and4 U_42 (.b(\g$8 ), .O(e0[0]), .c(\g$34 ), .a(\n.31 ), .d(w_44));
  inv \inst$0  (.O(\g$6 ), .a(x1[4]));  // a comment
  (* keep *) aoi22 U_12 (.c(w_12), .Y(\n.18 ), .a(x1[4]), .d(x1[3]), .b(\n.9 ));  // a comment
  buf u9 (.a(t2[12]), .Y(n15));
  (* keep *) aoi21 U_5 (.c(\t2[12] ), .Y(\t2[11] ), .b(\x1[4] ), .a(x1[3]));  // a comment
  (* keep *) xor2 \inst$33  (.a(\g$34 ),
      .b(w_37), .O(t0));
  andn2 U_40 (.O(\g$46 ), .b(w_44), .a(w_25));  // a comment
  mux2 u14 (.a(\g$8 ), .O(t2[9]), .s(\n.18 ), .b(\g$6 ));
  nor2 u15 (.b(n7), .a(\t2[11] ), .Z(n21)); /* a comment */
  assign e1 = \g$46 ;
  muxb u36 (.s(n40), .Z(n42), .\d[1] (t2[8]), .\d[0] (t0));
  aoi22 U_32 (.a(w_26), .c(x0[1]), .Y(t1[2]), .d(w_33), .b(t1[1]));
  or2 \inst$2  (.b(\g$6 ), .O(\g$8 ), .a(x0[1])); /* a comment */
  xnor2 U_1 (.O(n7),
      .b(\x0[0] ), .a(x1[3]));
  oai22 u19 (.c(\n.19 ), .a(\n.18 ), .b(x1[4]), .d(x1[2]), .Y(w_25));
  nor3 U_24 (.a(t2[11]), .Y(\n.30 ), .c(w_22), .b(w_26)); /* a comment */
  nor3 U_39 (.c(e0[2]), .b(\g$34 ), .Y(w_45), .a(w_12)); /* a comment */
  nor3 U_23 (.b(t2[8]), .a(w_28), .c(\t2[9] ), .Y(t2[7]));
  xnor2 u35 (.a(1'b0), .O(e0[2]), .b(\g$34 ));  // a comment
  aoi22 U_3 (.b(\g$8 ), .d(x1[4]), .Y(\n.9 ), .a(n7), .c(\x1[3] ));
  assign e2 = w_45;  // a comment
  (* keep *) or3 u11 (.a(t2[12]), .c(\n.9 ), .b(n15), .O(n17));  // a comment
  nor2 \inst$29  (.a(\n.31 ), .b(w_26), .Z(t2[5]));
  or3 \inst$37  (.O(n43),
      .b(n42), .a(w_33), .c(n40)); /* a comment */
  aoi22 \inst$6  (.c(x1[2]), .a(\g$6 ), .d(x1[4]), .Y(w_12), .b(\t2[11] ));
  assign e0[3] = e0[2];
  buf u30 (.a(t2[7]), .Y(t1[1]));
  xor2 u22 (.b(t2[9]), .O(w_28), .a(w_16));  // a comment
  xor2 u26 (.a(\g$6 ), .b(w_22), .O(\t2[6] ));  // a comment
  (* keep *) nor3 \inst$43  (.Y(n49), .a(1'b0), .c(w_22), .b(w_45));
  nand2 \inst$20  (.b(\t2[10] ), .a(n15), .Y(w_26));
endmodule
