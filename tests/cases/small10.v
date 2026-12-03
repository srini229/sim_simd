// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
module \case$1  (x0, e0, e1, e2, e3, e4);
  wire n53;
  wire w_73;
  wire w_74;
  output [6:5] e0;
  wire signed [5:0] t1;  // a comment
  wire w_42;
  wire [1:3] t0; /* a comment */
  wire n23;
  wire w_43; /* a comment */
  wire n63;  // a comment
  wire n51;
  wire w_72;
  wire n41; /* a comment */
  wire n64; /* a comment */
  input wire signed [14:5] x0;
  wire w_71;
  wire n77;
  output e1, e2, e3;
  wire n20;
  wire w_38;
  output wire e4;
  wire w_46; /* a comment */
  wire w_28;
  or3 u19 (.a(n20),
      .b(n26), .c(t1[4]), .O(\g$29 ));
  assign e4 = \g$61 ; /* a comment */
  aoi21 u2 (.a(t1[5]), .c(x0[10]), .b(\x0[14] ), .Y(\n.12 ));  // a comment
  assign e2 = \n.65 ;
  (* keep *) or3 \inst$49  (.c(n55), .O(\n.59 ), .a(\g$36 ), .b(n26));
  oai22 \inst$63  (.b(t1[3]), .a(w_72), .d(\n.70 ), .Y(w_73), .c(w_42));
  assign n26 = 1'b1;  // a comment
  xor3 \inst$66  (.O(\n.76 ), .b(\n.22 ), .a(w_72), .c(\n.37 ));
  inv \inst$6  (.a(x0[5]), .O(\g$16 ));
  ao22 \inst$55  (.a(n64), .O(\n.65 ), .d(\n.56 ), .c(\t0[1] ), .b(\g$36 ));
  aoi21 \inst$33  (.c(w_42), .a(w_39), .Y(w_43), .b(w_24));  // a comment
  (* keep *) oai21 U_48 (.b(\g$52 ),
      .a(\g$47 ), .c(\n.50 ), .Y(\n.58 )); /* a comment */
  and3 \inst$14  (.O(w_24), .c(n23), .b(\x0[12] ), .a(n20));
  ao22 u67 (.O(n77),
      .c(\n.65 ), .d(x0[12]), .a(\g$52 ), .b(\g$47 ));
  (* keep *) buf u1 (.Y(t1[5]), .a(x0[14]));
  (* keep *) and4 u25 (.b(\n.27 ),
      .c(w_28), .a(x0[12]), .O(\t0[1] ), .d(n23));
  nand3 u10 (.a(t1[3]), .b(x0[6]), .Y(n20), .c(t1[4]));
  mix6 u13 (.O(n23), .d(\x0[11] ), .b(t1[1]), .a(t1[3]), .f(\n.22 ), .e(\x0[10] ), .c(t1[5]));
  aoi21 \inst$62  (.Y(w_72), .a(x0[11]), .b(e0[6]), .c(\n.65 )); /* a comment */
  aoi22 \inst$7  (.Y(t1[3]), .d(\n.10 ), .c(t1[4]), .a(x0[11]), .b(x0[5])); /* a comment */
  mux2 \inst$5  (.O(\g$15 ), .b(t1[5]), .s(\g$14 ), .a(\x0[8] ));  // a comment
  mux4 u60 (.d(w_62), .c(n55), .a(\n.27 ), .b(\n.58 ), .s1(t1[5]), .s0(w_67), .O(\n.70 ));  // a comment
  nand2 \inst$20  (.b(w_24),
      .a(t1[5]), .Y(t1[0])); /* a comment */
  (* keep *) oai22 u24 (.d(t1[4]),
      .c(w_28), .b(\g$31 ), .a(n23), .Y(\n.34 ));
  (* keep *) nor3 \inst$40  (.b(x0[14]), .c(w_39), .a(w_38), .Y(\n.50 ));  // a comment
  xor4 U_8 (.c(\t1[3] ), .O(t1[2]), .a(x0[7]), .b(\x0[13] ), .d(\n.12 ));
  or2 U_11 (.a(t1[4]), .O(\n.21 ), .b(t1[3])); /* a comment */
  xor3 u0 (.c(x0[9]),
      .O(\n.10 ), .a(\x0[7] ), .b(x0[12]));
  assign e1 = 1'b1;  // a comment
  nor2 U_44 (.b(x0[8]), .a(\n.21 ), .Z(\n.54 ));
  oai21 \inst$26  (.c(\n.27 ), .Y(\g$36 ), .b(n26), .a(\n.33 ));  // a comment
  buf \inst$42  (.Y(\g$52 ),
      .a(\n.50 ));
  (* keep *) nand2 U_31 (.a(x0[9]), .b(\n.34 ), .Y(n41));
  (* keep *) ao22 \inst$30  (.a(t1[3]), .c(t1[0]), .b(\g$29 ), .O(\g$40 ), .d(t0[1]));
  mux2 U_38 (.b(w_39), .O(t0[2]), .s(w_42), .a(w_43));
  ao222 \inst$23  (.f(w_28),
      .b(x0[14]), .a(\g$29 ), .e(t1[0]), .c(\n.27 ), .O(\n.33 ), .d(\g$31 ));
  oai22 U_56 (.d(\n.59 ),
      .a(\n.44 ), .c(\n.58 ), .b(x0[6]), .Y(\e0[6] )); /* a comment */
  maj3 \inst$29  (.a(w_38), .b(t1[0]), .c(\n.34 ), .O(w_39));
  or4 U_21 (.c(n26), .d(n20), .O(\g$31 ), .a(t1[5]), .b(\t1[1] ));
  oai22 U_27 (.c(\n.34 ), .b(\g$15 ), .a(x0[6]), .d(t1[4]), .Y(\n.37 )); /* a comment */
  (* keep *) xor4 u64 (.a(\n.70 ), .O(w_74), .b(w_71), .c(w_73), .d(\g$25 ));  // a comment
  or2 u3 (.a(x0[13]), .b(\n.10 ), .O(t1[4])); /* a comment */
  (* keep *) nor3 u18 (.Y(w_28), .a(x0[9]), .c(\g$15 ), .b(n26));  // a comment
  (* keep *) mux4 U_35 (.c(\t1[5] ), .b(t0[1]), .a(\n.44 ), .O(\g$45 ), .d(\n.34 ), .s1(\x0[14] ), .s0(\n.33 ));  // a comment
  muxb \inst$17  (.s(\g$15 ), .Z(\n.27 ), .\d[1] (x0[8]), .\d[0] (n23));
  and4 U_65 (.c(\n.33 ), .d(w_72), .a(x0[8]), .b(w_71), .O(e0[5]));
  (* keep *) and4 \inst$53  (.b(w_62), .a(\n.59 ), .c(t0[3]), .O(n63), .d(\n.21 ));
  maj3 U_52 (.a(\n.50 ), .O(w_62), .b(e3), .c(\n.12 ));
  (* keep *) mux2 \inst$43  (.a(x0[10]), .O(n53), .s(n41), .b(t1[1])); /* a comment */
  mux4 u34 (.c(w_43), .a(t0[1]), .b(w_42), .s0(\g$16 ), .d(\g$15 ), .s1(\n.33 ), .O(\n.44 ));
  oai21 u50 (.Y(e3), .c(n55), .a(\n.59 ), .b(\g$52 ));
  orn2 U_28 (.O(w_38), .b(x0[7]), .a(\n.34 ));
  nor3 U_15 (.b(w_24), .c(t1[1]), .Y(\g$25 ), .a(n20));
  nand3 U_36 (.Y(w_46), .a(\x0[13] ), .b(\n.34 ), .c(t0[1]));
  orn2 \inst$47  (.a(\g$52 ), .O(t0[3]), .b(w_46));  // a comment
  maj3 \inst$57  (.b(t1[0]), .a(n26), .c(n64), .O(w_67));
  muxb U_61 (.s(x0[6]), .\d[0] (n41), .\d[1] (n63), .Z(w_71));
  and2 U_4 (.O(\g$14 ), .a(x0[8]), .b(x0[7]));
  or3 \inst$54  (.b(\n.56 ), .c(t1[5]), .O(n64), .a(\n.59 ));
  and2 U_22 (.b(t1[0]), .O(\g$32 ), .a(\g$25 )); /* a comment */
  nand2 \inst$51  (.Y(\g$61 ), .a(\t0[3] ), .b(e3));
  (* keep *) aoi22 U_41 (.a(n41), .b(\g$40 ), .Y(n51), .d(\g$47 ), .c(\n.50 ));
  ao22 \inst$12  (.a(\n.21 ),
      .b(n20), .d(\n.10 ), .c(\g$16 ), .O(\n.22 ));
  (* keep *) nor3 \inst$9  (.c(x0[8]), .Y(t1[1]), .b(t1[2]), .a(x0[6])); /* a comment */
  assign w_42 = 1'b1;  // a comment
  nor3 \inst$39  (.a(\g$40 ), .b(\n.12 ), .Y(\n.49 ), .c(w_43));
  mux4 \inst$46  (.s0(w_46), .d(\g$45 ), .O(\n.56 ), .b(t0[2]), .a(\g$32 ), .c(x0[13]), .s1(\g$47 ));
  aoi22 \inst$59  (.b(x0[11]), .c(n64), .Y(\g$69 ), .a(w_62), .d(w_67)); /* a comment */
  and3 \inst$45  (.c(t0[1]), .O(n55), .b(\n.54 ), .a(\n.44 ));
  assign \g$47  = 1'b0;  // a comment
endmodule
