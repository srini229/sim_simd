// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
(* top = 1 *)
module top (x0, x1, e0, e1, e2);
  wire w_20;
  wire signed [6:0] t1;  // a comment
  output wire [5:5] e0;
  wire w_27; /* a comment */
  output [2:1] e1;
  wire n11;  // a comment
  input x0;
  wire signed [0:3] t0;
  input signed [2:1] x1;
  wire w_8;
  wire w_13;
  output e2;
  or4 u3 (.b(\g$4 ), .c(x1[1]), .O(\g$6 ), .d(x1[2]), .a(x0));
  and4 \inst$20  (.b(\g$22 ), .O(\g$23 ), .c(\e1[2] ), .a(w_20), .d(w_15));
  and2 u0 (.a(x1[1]), .b(x1[2]), .O(\g$3 ));
  and2 U_6 (.a(n7), .O(\g$9 ), .b(\g$6 ));  // a comment
  nor2 U_19 (.b(e1[2]),
      .a(\g$12 ), .Z(\g$22 ));
  and2 \inst$14  (.b(\g$6 ),
      .O(\g$17 ), .a(\g$9 ));
  (* keep *) andn2 U_9 (.b(n11), .a(\g$4 ), .O(\g$12 ));
  (* keep *) nor3 \inst$10  (.Y(w_13),
      .c(\g$9 ), .b(t1[5]), .a(\g$3 ));  // a comment
  ao22 u2 (.c(x1[1]), .b(x0), .O(t1[6]), .a(x1[2]), .d(\g$4 ));
  aoi22 \inst$17  (.d(\g$9 ),
      .b(w_13), .a(w_8), .c(n11), .Y(w_20));
  (* keep *) and2 u8 (.b(\g$3 ), .O(n11), .a(\x1[1] ));  // a comment
  nor2 u24 (.Z(w_27), .a(\g$3 ), .b(w_15));
  (* keep *) mux4 u11 (.d(\g$4 ), .c(w_8), .O(w_14), .s0(x0), .s1(x1[2]), .b(n11), .a(t1[6]));  // a comment
  xor4 u7 (.c(x1[2]), .O(t1[5]), .b(\g$3 ), .d(x0), .a(t1[6])); /* a comment */
  inv \inst$1  (.O(\g$4 ), .a(x0));
  (* keep *) mix6 U_25 (.a(w_18),
      .c(w_20), .O(\g$28 ), .e(t1[6]), .d(n19), .b(\g$23 ), .f(w_14));  // a comment
  aoi22 u21 (.c(w_13),
      .Y(\n.24 ), .a(\g$22 ), .b(\g$12 ), .d(w_18)); /* a comment */
  or3 \inst$12  (.a(t1[6]), .b(n7), .c(\t1[5] ), .O(w_15));
  orn2 U_4 (.a(\g$3 ), .O(n7), .b(x0));
  (* keep *) andn2 u15 (.b(\g$17 ), .a(w_14), .O(w_18));
  and3 U_16 (.b(w_18), .c(w_13), .a(\g$17 ), .O(n19));
  assign e1[1] = t1[3];
  and2 \inst$18  (.a(w_8),
      .b(\g$12 ), .O(e1[2]));
  and3 u22 (.a(w_13), .b(w_14), .c(\n.24 ), .O(t1[3])); /* a comment */
  assign e2 = t1[3];  // a comment
  ao22 u5 (.c(x0), .d(\t1[6] ), .O(w_8), .b(\g$6 ), .a(x1[2]));
  xor4 \inst$23  (.d(t1[6]), .c(\g$22 ), .a(\t1[3] ), .b(n19), .O(\n.26 )); /* a comment */
  assign e0[5] = \g$23 ;
  (* keep *) ao222 u13 (.a(n7), .b(w_14), .e(\g$4 ), .d(\g$12 ), .c(t1[6]), .f(\t1[5] ), .O(t1[4]));  // a comment
endmodule
