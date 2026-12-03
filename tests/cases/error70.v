// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
module miter (x0, x1, x2, x3, x4, x5, x6, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, e10, e11, e12, e13, e14, e15, e16, e17, e18, e19, e20, e21, e22, e23);
  wire w_224; /* a comment */
  output e0, e1, e2;
  wire signed [0:2] t2;
  wire n186;
  wire w_283;  // a comment
  wire n184;  // a comment
  wire n218;
  wire n149; /* a comment */
  output [0:2] e3;
  wire w_43;
  output e4,
      e5;
  wire n157;  // a comment
  wire t0;
  output signed [0:0] e6;
  wire n100;
  wire n192;
  wire [6:5] t3; /* a comment */
  wire w_166;
  wire n39;
  output [1:0] e7;
  wire w_243;
  output wire e8, e9; /* a comment */
  output [2:0] e10;
  input [2:0] x1;
  wire w_177;
  output wire [2:1] e11;  // a comment
  wire w_295;
  output e12;  // a comment
  input x0; /* a comment */
  input x2;  // a comment
  wire w_12;
  wire n55;  // a comment
  wire n285;  // a comment
  output [7:0] e13; /* a comment */
  wire w_215; /* a comment */
  input wire signed [2:1] x5; /* a comment */
  input wire [1:2] x3;  // a comment
  output signed [12:5] e14;
  wire n183;  // a comment
  output e15, e16; /* a comment */
  wire n47;
  wire n294; /* a comment */
  wire n19; /* a comment */
  output [0:0] e17;
  wire n226;
  output wire e18;  // a comment
  wire n80; /* a comment */
  wire w_69;
  wire n232;  // a comment
  wire n37;
  output [7:0] e19;
  wire w_114;
  wire n33;  // a comment
  wire w_175;
  wire w_103; /* a comment */
  wire n73;
  wire w_207;  // a comment
  wire w_131;
  output [7:0] e20;  // a comment
  wire w_129;
  wire w_137;  // a comment
  output [0:1] e21;  // a comment
  wire w_57;  // a comment
  output wire signed [7:0] e22;
  wire t1;
  output [0:4] e23;
  input x4;
  wire w_28;
  wire n90;
  wire n307;
  input wire x6;  // a comment
  wire n191;
  wire w_250; /* a comment */
  wire w_120;
  wire n170;
  wire w_22;
  wire w_260;  // a comment
  (* keep *) mux4 \inst$27  (.b(\n.30 ), .s1(\g$34 ), .O(w_38), .a(t2[2]), .c(n35), .s0(t2[1]), .d(w_28));
  inv u161 (.a(e19[7]), .O(w_172));
  and3 U_100 (.O(\n.111 ), .b(\g$105 ), .c(\g$106 ), .a(\n.110 ));
  buf U_197 (.a(w_79), .Y(\g$208 ));  // a comment
  ao22 \inst$256  (.d(1'b0), .O(n267), .b(\n.256 ), .a(e7[1]), .c(\g$174 )); /* a comment */
  oai22 U_252 (.b(\n.256 ), .a(\g$200 ), .d(e20[4]), .c(\n.14 ), .Y(w_263)); /* a comment */
  (* keep *) xnor2 U_53 (.O(t1), .a(\n.63 ), .b(\g$50 ));  // a comment
  assign e14[12] = \n.169 ;
  xor3 U_234 (.b(w_243), .c(e19[7]), .a(\g$241 ), .O(e2));
  buf \inst$205  (.Y(\g$216 ), .a(\n.212 )); /* a comment */
  (* keep *) mux2 U_196 (.a(\n.188 ), .s(n149), .O(w_207), .b(n202));
  (* keep *) ao222 u211 (.d(n89),
      .b(\n.210 ), .f(n213), .e(w_215), .c(n218), .a(w_166), .O(e21[0]));
  nor2 U_242 (.Z(w_253),
      .a(\g$249 ), .b(\n.31 ));
  aoi22 \inst$19  (.Y(\n.30 ), .d(x5[1]), .c(x5[2]), .a(\n.23 ), .b(\n.11 ));  // a comment
  or3 u98 (.c(n33), .a(\g$106 ), .O(n109), .b(\g$97 )); /* a comment */
  inv \inst$231  (.O(\e10[1] ), .a(\g$161 ));
  muxb U_246 (.\d[1] (n251), .\d[0] (w_156), .s(w_250), .Z(\g$257 ));
  (* keep *) ao22 u122 (.d(w_131), .b(e12), .c(\g$128 ), .a(w_122), .O(w_133));  // a comment
  nand2 \inst$47  (.Y(\g$58 ), .b(n46), .a(\g$24 ));
  buf \inst$46  (.a(\n.54 ),
      .Y(w_57)); /* a comment */
  (* keep *) nor2 U_52 (.b(\n.41 ),
      .a(t3[5]), .Z(\n.63 ));  // a comment
  muxb \inst$148  (.\d[1] (e22[7]), .s(w_117), .\d[0] (n157), .Z(n159));
  xor3 \inst$116  (.c(w_122), .b(\n.124 ), .a(w_117), .O(w_127));
  mux2 u156 (.a(\g$81 ), .b(\g$161 ), .O(\g$167 ), .s(w_158));  // a comment
  xnor2 u0 (.b(x6), .O(\n.11 ), .a(x1[0]));
  nor3 \inst$16  (.b(x2), .Y(\g$27 ), .c(t3[6]), .a(\g$25 ));
  xor3 u97 (.a(w_103), .O(w_108), .c(\g$101 ), .b(\n.92 ));  // a comment
  assign e11[2] = \e21[0] ;
  (* keep *) nand3 U_95 (.b(n26), .Y(\g$106 ), .c(w_38), .a(\g$68 ));  // a comment
  nor3 u71 (.Y(\n.82 ), .b(n37), .c(n33), .a(n47));
  (* keep *) muxb \inst$6  (.s(x4), .Z(t2[0]), .\d[0] (x5[2]), .\d[1] (t3[5]));
  maj3 U_168 (.O(\n.179 ), .b(w_171), .c(w_175), .a(\g$174 ));
  xor2 \inst$299  (.b(w_295),
      .O(e14[5]), .a(\g$68 )); /* a comment */
  (* keep *) or4 u253 (.a(e10[1]), .d(w_259), .c(\g$262 ), .O(n264), .b(\g$105 ));
  andn2 u296 (.b(\n.306 ), .a(w_253), .O(n307));
  nand3 U_34 (.Y(\g$45 ),
      .c(\g$34 ), .a(x1[2]), .b(t2[2]));
  mux4 U_44 (.c(w_42), .d(w_48), .s0(\n.44 ), .b(n33), .s1(x2), .O(n55), .a(n46)); /* a comment */
  aoi21 U_290 (.b(\g$291 ), .Y(\g$301 ), .a(n294), .c(\g$290 ));
  or2 \inst$195  (.a(n199), .b(n90), .O(e19[6]));  // a comment
  (* keep *) mix6 \inst$206  (.d(\g$56 ), .b(e19[0]), .c(\n.211 ), .e(n213), .O(\g$217 ), .f(\n.88 ), .a(w_205)); /* a comment */
  (* keep *) oai22 U_4 (.c(x1[2]), .d(x1[1]), .Y(t3[5]), .a(x1[0]), .b(x6)); /* a comment */
  mux4 \inst$32  (.d(\n.40 ), .s0(w_32), .s1(\n.31 ), .b(n35), .O(w_43), .c(n37), .a(\g$27 ));
  or3 U_185 (.c(n186), .a(w_193), .O(\g$196 ), .b(e13[7]));  // a comment
  muxb u186 (.\d[0] (n187), .\d[1] (n186), .Z(\g$197 ), .s(w_193)); /* a comment */
  or2 u152 (.O(\n.163 ), .a(n157), .b(e22[7]));
  or3 \inst$151  (.c(\n.155 ), .a(e22[7]), .b(w_158), .O(e10[0]));  // a comment
  (* keep *) mux4 \inst$241  (.O(w_252), .c(e10[1]), .s1(w_247), .a(\g$249 ), .s0(\g$241 ), .b(n37), .d(n248)); /* a comment */
  assign e13[6] = \g$174 ;
  orn2 U_124 (.b(w_52), .a(w_113), .O(\n.135 ));
  tie1 u254 (.O(\g$265 )); /* a comment */
  oai21 u20 (.a(\g$29 ), .Y(\n.31 ), .b(\g$24 ), .c(n26));  // a comment
  xor4 u245 (.d(n251), .O(\n.256 ), .b(w_253), .c(1'b0), .a(\g$244 ));
  (* keep *) or2 u269 (.b(1'b0), .O(\n.280 ), .a(\t2[2] ));
  nor2 u249 (.a(\n.71 ), .b(w_42), .Z(w_260));
  assign e23[3] = 1'b1;
  orn2 u13 (.O(\g$24 ), .b(x0), .a(x1[1]));
  mux2 u39 (.s(\n.40 ), .b(x4), .a(\g$49 ), .O(\g$50 ));
  (* keep *) or2 U_118 (.b(w_117), .O(w_129), .a(t2[2]));
  (* keep *) nand3 U_104 (.Y(w_115), .b(w_108), .a(\g$107 ), .c(\n.44 ));
  nand2 u25 (.a(\g$29 ),
      .Y(\t2[2] ), .b(\n.14 ));
  ao222 U_36 (.O(n47),
      .c(n39), .a(\n.31 ), .e(\n.41 ), .f(\n.40 ), .d(\n.44 ), .b(\g$25 ));
  aoi22 U_193 (.Y(e14[9]), .d(n199), .a(\g$200 ), .c(n46), .b(\g$201 )); /* a comment */
  mix6 U_267 (.O(\n.278 ), .f(w_122), .c(e22[0]), .b(n267), .d(\g$277 ), .e(n274), .a(\n.271 ));
  nand3 \inst$218  (.Y(\n.229 ), .c(n226), .b(\g$227 ), .a(\g$219 ));
  oai21 u223 (.a(n109), .Y(\n.234 ), .c(n230), .b(\n.110 ));
  (* keep *) ao22 U_215 (.d(e21[0]),
      .O(n226), .a(\g$217 ), .c(w_215), .b(w_224));  // a comment
  assign e14[8] = e14[9]; /* a comment */
  nand3 u214 (.Y(\g$225 ), .c(n213), .b(n218), .a(\g$219 ));
  (* keep *) nor3 \inst$135  (.a(\n.144 ), .b(w_137), .c(t0), .Y(e0)); /* a comment */
  maj3 \inst$180  (.O(n191), .a(\n.179 ), .b(\n.180 ), .c(w_185));
  aoi21 u143 (.b(e0), .c(e16), .Y(e22[7]), .a(\n.144 )); /* a comment */
  or2 U_137 (.a(w_140), .O(n148), .b(w_113)); /* a comment */
  mux4 \inst$284  (.s0(\n.280 ), .s1(\g$290 ), .c(w_103), .a(n55), .O(w_295), .b(n46), .d(e22[2])); /* a comment */
  oai21 u45 (.Y(\g$56 ), .a(n53), .b(\n.30 ), .c(\g$50 ));
  aoi21 \inst$179  (.Y(e13[7]), .b(n184), .a(w_74), .c(\n.179 ));
  or3 u190 (.b(w_16), .O(\g$201 ), .a(e13[7]), .c(\g$83 ));
  tie1 \inst$293  (.O(\n.304 )); /* a comment */
  assign e13[1:0] = {\e10[0] , e15};  // a comment
  assign e23[4] = e22[0];
  assign e7[0] = \g$301 ; /* a comment */
  nand2 u70 (.Y(\g$81 ), .b(w_12), .a(w_77)); /* a comment */
  oai22 U_182 (.a(n149), .b(n186), .d(e13[5]), .Y(w_193), .c(n181));
  (* keep *) buf U_227 (.a(\n.144 ), .Y(e10[2]));
  (* keep *) tie0 \inst$132  (.O(e22[2]));
  (* keep *) orn2 \inst$212  (.b(e13[5]), .a(\n.144 ), .O(n223));
  (* keep *) or4 \inst$229  (.d(n230), .c(n187), .a(\n.229 ), .O(\e13[4] ), .b(\e10[2] ));
  mux4 U_279 (.s0(\n.286 ), .a(w_283), .O(\g$290 ), .b(x4), .d(\n.278 ), .s1(n285), .c(e19[3]));  // a comment
  oai21 \inst$8  (.a(x0),
      .b(\x5[1] ), .Y(n19), .c(x4));  // a comment
  buf \inst$107  (.a(n109), .Y(\g$118 ));
  (* keep *) ao222 \inst$144  (.e(e16), .d(w_127), .c(e0), .b(w_115), .a(n151), .f(e22[2]), .O(\n.155 ));
  assign e8 = e2;
  buf u133 (.a(n132), .Y(\n.144 )); /* a comment */
  mux2 u22 (.a(\g$27 ),
      .O(n33), .s(w_16), .b(\n.21 ));
  nor2 u61 (.b(\n.62 ), .Z(\n.72 ), .a(\n.63 ));
  oai21 \inst$29  (.b(w_28), .a(\g$34 ), .Y(\n.40 ), .c(n37));  // a comment
  (* keep *) ao222 u265 (.d(\n.269 ), .c(n264), .b(\n.271 ), .f(\g$265 ), .a(\n.254 ), .e(e22[0]), .O(\g$276 ));
  assign e3[2] = \n.195 ;
  inv \inst$96  (.O(\g$107 ), .a(\g$106 )); /* a comment */
  andn2 \inst$224  (.b(n223), .a(\n.229 ), .O(\g$235 ));
  (* keep *) oai22 U_110 (.d(t0),
      .a(\n.51 ), .c(\g$49 ), .Y(e1), .b(w_120));
  (* keep *) xor2 u87 (.b(e19[4]), .a(\g$27 ), .O(\g$98 ));
  ao22 U_90 (.a(\x1[2] ), .O(\g$101 ), .c(w_96), .d(\e19[4] ), .b(\n.92 ));
  (* keep *) mix6 U_78 (.d(\n.82 ), .f(\n.78 ), .c(w_65), .e(w_57), .O(n89), .b(n80), .a(\g$84 ));
  and2 u243 (.a(\g$249 ), .b(n189), .O(\n.254 ));
  xor3 \inst$240  (.O(n251), .c(w_243), .b(n248), .a(\n.188 ));  // a comment
  muxb U_83 (.Z(e19[4]), .\d[0] (w_91), .s(\n.88 ), .\d[1] (n89));
  maj3 \inst$111  (.a(n46), .c(e1), .b(\g$56 ), .O(w_122));  // a comment
  or3 \inst$130  (.b(w_140),
      .c(n55), .O(w_141), .a(n132));
  xnor2 u24 (.O(n35),
      .b(\g$34 ), .a(n33));
  ao222 \inst$115  (.d(\g$93 ), .e(n47), .a(x2), .b(\n.111 ), .c(e1), .O(e3[0]), .f(w_117));
  ao222 \inst$159  (.O(n170),
      .f(\n.169 ), .b(t2[0]), .e(t2[2]), .c(n165), .a(w_158), .d(e10[0]));  // a comment
  aoi21 \inst$289  (.Y(\n.300 ), .c(\g$299 ), .b(\n.123 ), .a(w_224));
  assign \n.272  = 1'b0;
  mix6 U_38 (.O(\g$49 ), .c(w_38), .b(w_42), .f(\n.40 ), .d(n47), .a(w_32), .e(\n.41 ));
  (* keep *) xnor2 \inst$86  (.b(\g$25 ), .O(\g$97 ), .a(\g$93 ));
  (* keep *) or2 \inst$58  (.O(w_69), .b(w_65), .a(\n.60 ));
  and2 u277 (.b(\g$276 ),
      .O(n288), .a(\n.281 ));
  (* keep *) orn2 u170 (.O(n181), .a(w_42), .b(w_172)); /* a comment */
  or3 U_26 (.O(n37), .b(t2[2]), .a(x0), .c(w_28));
  nand3 u5 (.c(x3[2]),
      .b(t3[6]), .a(x0), .Y(w_16));
  ao222 u176 (.O(n187), .d(n87), .a(\n.179 ), .f(e13[5]), .b(1'b0), .e(\n.63 ), .c(\g$56 ));
  nand3 U_112 (.b(w_120), .Y(\n.123 ), .a(w_113), .c(n89));
  xnor2 \inst$102  (.a(w_108),
      .O(w_113), .b(\g$106 ));
  oai21 U_174 (.a(w_175), .c(n181), .b(1'b0), .Y(w_185));
  muxb u192 (.\d[0] (\g$197 ), .Z(\g$203 ), .s(\g$196 ), .\d[1] (\t3[6] ));
  or3 u114 (.a(\n.124 ),
      .c(w_122), .O(e12), .b(w_12));
  xor2 U_270 (.O(\n.281 ), .a(n274), .b(e11[1]));
  and2 \inst$274  (.b(e1), .a(1'b0), .O(n285));  // a comment
  aoi22 \inst$74  (.Y(\n.85 ), .d(\g$18 ), .a(n19), .c(w_74), .b(\g$83 )); /* a comment */
  aoi22 U_69 (.c(\n.72 ), .b(\n.76 ), .a(\g$75 ), .Y(n80), .d(w_74));
  xor4 \inst$92  (.b(w_96), .O(w_103), .a(w_91), .d(\g$25 ), .c(n26)); /* a comment */
  assign e19[2:1] = {\n.212 , \g$276 };
  (* keep *) nand3 U_140 (.b(e22[2]), .a(e16), .Y(n151), .c(e0));  // a comment
  (* keep *) mux4 U_232 (.O(w_243), .a(\n.67 ), .s0(\g$241 ), .c(w_43), .d(\g$236 ), .b(e13[2]), .s1(e10[1]));  // a comment
  (* keep *) andn2 u275 (.a(\n.62 ), .b(1'b0), .O(\n.286 ));
  nand2 u172 (.b(w_103), .a(\n.173 ), .Y(n183));
  aoi22 U_198 (.Y(\e19[0] ), .b(n198), .d(\g$128 ), .a(\g$200 ), .c(\n.30 ));
  aoi21 u63 (.Y(w_74), .c(x4), .a(n73), .b(\g$68 ));
  nand3 \inst$3  (.b(x5[2]), .a(\x1[1] ), .c(x1[0]), .Y(\n.14 )); /* a comment */
  xor2 U_273 (.a(\g$275 ), .b(1'b0), .O(n284));
  ao22 \inst$166  (.b(n170), .c(w_122), .d(w_172), .O(w_177), .a(\e19[3] )); /* a comment */
  xor3 \inst$283  (.c(\n.289 ),
      .a(\n.292 ), .b(e13[2]), .O(n294));  // a comment
  xor3 u113 (.a(x4), .b(\n.123 ), .c(\g$105 ), .O(\n.124 )); /* a comment */
  or2 U_150 (.b(e22[7]), .O(\g$161 ), .a(w_140));  // a comment
  buf U_178 (.a(n183), .Y(n189));  // a comment
  (* keep *) xor2 U_2 (.b(x6), .O(t3[6]), .a(x2));  // a comment
  nor3 u120 (.Y(w_131), .b(w_127), .c(e20[1]), .a(\g$128 ));
  (* keep *) or4 u146 (.b(e21[1]), .c(n149), .a(\g$105 ), .O(n157), .d(\g$145 ));  // a comment
  assign e17[0] = w_48;
  mix6 \inst$208  (.c(\n.211 ), .b(\n.212 ), .O(\g$219 ), .f(w_207), .e(\g$214 ), .d(w_215), .a(n149));
  nor3 U_30 (.b(n39), .c(\g$18 ), .Y(\n.41 ), .a(\n.40 ));
  (* keep *) oai22 \inst$204  (.c(n213), .a(n100), .Y(w_215), .d(\g$208 ), .b(e19[0]));
  assign e13[3] = \n.116 ; /* a comment */
  and2 \inst$298  (.O(e3[1]), .a(n226), .b(\g$299 ));
  xor2 U_183 (.O(e15), .b(e13[5]), .a(n186)); /* a comment */
  aoi22 \inst$89  (.Y(n100), .a(\n.14 ), .c(t2[0]), .d(n89), .b(\g$98 ));
  (* keep *) or3 \inst$169  (.a(\n.51 ),
      .O(\n.180 ), .b(\g$75 ), .c(\g$45 )); /* a comment */
  orn2 u247 (.b(1'b0), .O(e20[4]), .a(\n.67 )); /* a comment */
  mux2 \inst$76  (.s(\g$83 ), .O(n87), .b(w_79), .a(w_77));
  ao222 U_57 (.O(\g$68 ), .e(\n.63 ), .a(\t2[1] ), .c(1'b1), .f(\n.23 ), .d(n19), .b(w_65));
  (* keep *) inv U_262 (.a(\n.271 ), .O(\g$273 ));
  and3 u28 (.a(\n.31 ), .b(n37), .c(n33), .O(n39));
  and4 \inst$181  (.O(n192), .a(\n.180 ), .c(n187), .d(e13[7]), .b(\n.188 ));  // a comment
  assign e20[7:5] = {w_141, \g$101 , e15};  // a comment
  and2 U_117 (.O(\g$128 ), .b(\n.116 ), .a(n53));  // a comment
  and4 \inst$9  (.O(t2[1]),
      .d(x1[0]), .c(x6), .b(\g$18 ), .a(t2[0])); /* a comment */
  oai21 u40 (.b(\g$49 ), .c(\g$24 ), .a(\n.44 ), .Y(\n.51 ));
  nand3 u278 (.c(\n.278 ),
      .Y(\n.289 ), .b(1'b0), .a(n288));
  (* keep *) inv U_101 (.a(w_28),
      .O(e18));
  nor3 u82 (.a(\g$83 ), .c(\n.88 ), .Y(\g$93 ), .b(\n.85 ));
  and4 u286 (.c(n294),
      .a(\n.286 ), .b(n296), .d(\g$290 ), .O(\g$297 ));
  ao222 \inst$163  (.f(\g$167 ), .d(\e10[0] ), .b(e19[3]), .e(w_166), .a(\g$164 ), .O(\g$174 ), .c(\n.110 )); /* a comment */
  and3 U_145 (.b(\g$153 ), .O(w_156), .c(e0), .a(e22[7]));  // a comment
  and3 \inst$42  (.O(n53), .a(n26), .c(\g$45 ), .b(\n.44 ));
  nor2 u35 (.a(w_38), .Z(n46), .b(x5[2]));
  (* keep *) buf U_51 (.a(\g$59 ), .Y(\n.62 ));  // a comment
  assign e14[6] = \g$197 ;
  and2 \inst$67  (.a(x0), .b(t0), .O(\n.78 )); /* a comment */
  (* keep *) nor3 u233 (.b(n26), .Y(\g$244 ), .a(n213), .c(\g$235 ));  // a comment
  (* keep *) aoi22 \inst$41  (.a(n39), .b(x1[2]), .d(t2[1]), .Y(w_52), .c(n47));
  and3 U_62 (.b(n26),
      .a(\g$61 ), .c(\n.71 ), .O(n73));  // a comment
  (* keep *) xor4 \inst$37  (.b(x1[0]), .d(t2[2]), .c(n37), .O(w_48), .a(x1[2])); /* a comment */
  mux2 \inst$59  (.s(\g$68 ), .O(t0), .b(w_52), .a(n37));
  nand3 u191 (.c(\g$196 ), .b(e19[3]), .Y(n202), .a(\g$161 ));  // a comment
  (* keep *) xnor2 u65 (.b(n73), .a(n33), .O(\n.76 ));
  and2 u126 (.b(\e3[0] ), .O(w_137), .a(\g$128 ));
  oai21 U_173 (.a(\n.134 ), .c(\n.180 ), .b(t0), .Y(n184)); /* a comment */
  nand3 u1 (.b(x2), .a(x3[1]), .c(x1[2]), .Y(w_12));
  and2 U_154 (.b(\n.163 ), .O(n165), .a(\g$161 ));
  maj3 u79 (.O(n90), .a(w_79), .c(n89), .b(n87));  // a comment
  and3 u187 (.a(n191), .b(w_193), .O(n198), .c(n47));
  (* keep *) nor3 U_84 (.Y(w_95), .b(\n.85 ), .c(\n.92 ), .a(w_38));
  xnor2 U_217 (.b(\g$217 ), .a(\n.30 ), .O(\g$228 ));  // a comment
  xor4 u219 (.a(\g$221 ), .b(\n.63 ), .c(n202), .O(n230), .d(n223));  // a comment
  or4 U_81 (.b(n89), .a(w_91), .O(\n.92 ), .c(1'b0), .d(w_69));
  and2 \inst$56  (.O(\n.67 ), .a(\g$58 ), .b(w_52));
  aoi21 U_184 (.Y(\n.195 ), .c(\n.54 ), .a(n80), .b(e15));
  nand2 \inst$167  (.a(n80), .Y(n178), .b(w_177));
  (* keep *) xor3 U_207 (.b(\g$29 ), .a(\n.123 ), .O(n218), .c(1'b0));  // a comment
  and2 \inst$248  (.a(\g$257 ), .O(w_259), .b(n248));
  nand3 U_158 (.b(\n.134 ),
      .Y(\n.169 ), .a(e19[7]), .c(\g$167 ));
  mux4 u263 (.b(\n.62 ), .a(e22[0]), .c(\g$265 ), .d(e21[1]), .s1(\g$49 ), .O(n274), .s0(t0));
  inv \inst$238  (.O(\g$249 ), .a(w_246));
  (* keep *) and2 U_138 (.b(\n.72 ),
      .O(n149), .a(\n.144 ));  // a comment
  assign e7[1] = 1'b1; /* a comment */
  assign w_175 = 1'b1;
  aoi21 u264 (.a(\g$216 ), .c(n274), .b(\g$265 ), .Y(\g$275 ));
  assign \e14[7]  = \n.210 ;
  xor2 \inst$85  (.O(w_96), .a(x5[1]), .b(\e19[4] ));
  assign e4 = n213; /* a comment */
  nor2 U_162 (.Z(\n.173 ), .a(\g$45 ), .b(w_171)); /* a comment */
  ao22 u123 (.O(\n.134 ), .d(\n.123 ), .b(\n.88 ), .c(n132), .a(w_129));
  maj3 u141 (.b(w_133), .O(\g$152 ), .c(\n.142 ), .a(\n.76 ));  // a comment
  oai21 \inst$23  (.Y(\g$34 ), .a(\x5[2] ), .b(\g$25 ), .c(t2[0]));
  nor2 U_281 (.b(n285), .a(w_133), .Z(\n.292 )); /* a comment */
  (* keep *) and3 u93 (.c(w_52), .O(\n.104 ), .b(\g$93 ), .a(w_28));
  (* keep *) maj3 u276 (.a(w_114),
      .c(\n.278 ), .b(\g$276 ), .O(n287));  // a comment
  aoi22 U_259 (.d(e14[10]), .c(n264), .b(w_205), .Y(e22[0]), .a(w_259));
  (* keep *) mix6 U_11 (.O(w_22), .a(n19), .b(x3[1]), .e(\n.11 ), .c(\n.14 ), .f(\g$18 ), .d(x0));
  aoi21 U_216 (.Y(\g$227 ), .b(e21[0]), .a(\g$221 ), .c(\g$220 )); /* a comment */
  oai21 u18 (.a(\n.23 ), .Y(\g$29 ), .b(t2[1]), .c(\g$27 ));
  assign e22[1] = \g$214 ; /* a comment */
  and2 U_230 (.b(\g$24 ), .O(\g$241 ), .a(n226));  // a comment
  and3 U_255 (.c(\g$24 ), .O(e14[10]), .a(\g$257 ), .b(\g$29 ));
  (* keep *) mux2 U_91 (.s(w_95), .b(1'b0), .O(e11[1]), .a(\t2[0] ));
  xor2 U_236 (.a(\g$241 ), .b(\g$244 ), .O(w_247));
  nor2 u160 (.b(n165), .a(e20[1]), .Z(w_171));
  mux4 \inst$77  (.O(\n.88 ), .s1(w_77), .a(w_69), .d(\n.76 ), .b(\n.82 ), .c(n80), .s0(\n.78 ));
  assign e20[3:2] = {\n.278 , e3[1]};
  nand2 U_119 (.b(e3[0]), .Y(\n.130 ), .a(e1));
  xnor2 \inst$235  (.a(\g$237 ),
      .O(w_246), .b(\n.88 ));
  maj3 U_10 (.b(\x5[1] ), .a(t3[6]), .c(t3[5]), .O(\n.21 ));
  mux2 U_177 (.b(w_185), .O(\n.188 ), .s(n178), .a(\n.135 ));
  (* keep *) or3 u64 (.b(x5[2]), .c(w_32), .a(\n.30 ), .O(\g$75 ));  // a comment
  orn2 u21 (.a(\g$25 ), .O(w_32), .b(w_22));
  (* keep *) aoi21 u157 (.b(e10[0]), .Y(\e19[3] ), .c(t2[1]), .a(w_158));  // a comment
  (* keep *) aoi22 U_108 (.Y(\e20[1] ),
      .d(\n.111 ), .b(w_114), .a(e18), .c(\g$84 ));
  xor3 \inst$15  (.b(x1[2]), .O(n26), .a(n19), .c(\g$25 ));  // a comment
  assign \e20[0]  = n192;
  (* keep *) mux4 u99 (.a(\g$106 ), .O(\n.110 ), .d(w_103), .s0(n100), .c(\g$107 ), .s1(\g$105 ), .b(\g$98 ));
  (* keep *) and3 u7 (.a(x6), .O(\g$18 ), .c(\n.14 ), .b(w_12));
  nor2 \inst$134  (.a(x2), .b(\g$75 ), .Z(\g$145 ));
  assign e6[0] = e23[3];
  xnor2 u202 (.O(n213), .a(\g$203 ), .b(e14[9]));
  maj3 \inst$295  (.c(e23[3]), .b(\n.234 ), .a(n294), .O(\n.306 ));
  oai21 u210 (.c(w_215),
      .a(\g$219 ), .b(1'b0), .Y(\g$221 ));
  xor2 U_129 (.a(\g$128 ),
      .O(w_140), .b(\n.134 ));
  ao22 u103 (.O(w_114), .c(n109), .b(w_113), .a(w_103), .d(w_38));
  inv \inst$147  (.O(w_158), .a(e0));
  (* keep *) xor3 \inst$201  (.a(e14[9]),
      .c(n53), .O(\n.212 ), .b(w_205));
  and4 U_287 (.c(w_295), .O(w_298), .d(\g$297 ), .b(x2), .a(\g$98 )); /* a comment */
  nand2 \inst$33  (.a(t2[2]), .b(\g$34 ), .Y(\n.44 ));  // a comment
  and3 U_189 (.c(w_16), .b(1'b0), .a(n198), .O(\g$200 ));  // a comment
  mix6 U_288 (.b(\g$297 ), .d(\n.155 ), .a(w_295), .f(\n.289 ), .e(\n.144 ), .c(n296), .O(\g$299 ));
  nand2 \inst$125  (.b(\n.134 ), .Y(\g$136 ), .a(w_131));  // a comment
  mux2 \inst$14  (.O(\g$25 ), .s(t3[5]), .b(\n.21 ), .a(w_12));  // a comment
  assign e22[5:3] = {\g$201 , n198, e14[9]};
  (* keep *) nand2 U_213 (.b(n223), .Y(w_224), .a(\g$214 ));
  (* keep *) and4 \inst$43  (.c(t2[1]), .O(\n.54 ), .d(\g$50 ), .a(w_48), .b(\n.44 ));
  nand2 U_72 (.a(w_43), .Y(\g$83 ), .b(\g$68 ));
  (* keep *) nor3 U_149 (.Y(e19[7]), .b(\g$75 ), .a(w_156), .c(w_158));  // a comment
  (* keep *) and2 \inst$285  (.a(\n.14 ),
      .b(\g$25 ), .O(n296));  // a comment
  nand3 U_280 (.Y(\g$291 ),
      .b(n287), .c(\n.281 ), .a(w_283)); /* a comment */
  nand2 u237 (.a(e2), .b(\g$237 ), .Y(n248));
  ao222 u194 (.O(w_205), .c(\n.169 ), .b(n198), .f(n202), .a(w_137), .e(\g$197 ), .d(\g$58 ));  // a comment
  and4 u49 (.c(w_57), .a(n37), .O(\n.60 ), .b(\g$49 ), .d(\g$59 ));
  nor3 \inst$294  (.b(\n.179 ), .c(\n.304 ), .a(n296), .Y(\n.305 ));
  nand3 \inst$136  (.c(n73), .b(1'b0), .a(w_140), .Y(e16));
  nand2 u80 (.Y(w_91), .a(\n.82 ), .b(n89));
  or2 \inst$171  (.a(n170), .O(e13[5]), .b(w_172));  // a comment
  andn2 U_54 (.b(n53), .O(w_65), .a(\g$59 ));
  (* keep *) orn2 U_266 (.O(\g$277 ),
      .b(\n.124 ), .a(\n.268 ));
  xor3 \inst$139  (.a(w_95), .O(e21[1]), .c(\g$145 ), .b(\n.110 ));
  mux2 \inst$221  (.b(n230),
      .s(\g$83 ), .a(t2[2]), .O(n232)); /* a comment */
  (* keep *) oai22 u251 (.c(\g$257 ),
      .d(w_215), .Y(\g$262 ), .a(e20[4]), .b(n251));
  aoi22 U_142 (.d(e0), .Y(\g$153 ), .b(w_141), .a(n149), .c(n148));
  nand2 U_106 (.b(w_113),
      .a(\g$106 ), .Y(w_117));
  (* keep *) mux2 u48 (.a(w_48), .O(\g$59 ), .b(n53), .s(x2));
  nor2 U_225 (.Z(\g$236 ),
      .b(n226), .a(w_224));
  nand3 \inst$203  (.Y(\g$214 ), .b(\g$93 ), .a(n55), .c(\n.44 ));
  assign {e23[0], e23[1], e23[2]} = {\g$197 , 1'b0, n178};
  aoi21 \inst$31  (.b(n37),
      .a(n33), .Y(w_42), .c(x2));
  (* keep *) and4 U_66 (.c(w_65), .O(w_77), .d(\n.71 ), .a(x1[1]), .b(w_32));
  nand3 U_222 (.a(\n.229 ), .c(w_129), .b(\g$228 ), .Y(e9));
  nor3 u73 (.a(w_79), .c(\n.82 ), .b(\n.72 ), .Y(\g$84 )); /* a comment */
  nand3 u297 (.b(\g$152 ), .Y(w_308), .c(n307), .a(\g$98 ));
  assign e19[5] = \n.272 ;  // a comment
  muxb U_220 (.\d[1] (n226), .\d[0] (\g$220 ), .Z(\e13[2] ), .s(n230));
  (* keep *) nor2 U_291 (.b(n296), .a(\n.155 ), .Z(\g$302 ));
  oai21 u209 (.Y(\g$220 ), .a(n218), .b(e19[0]), .c(w_141)); /* a comment */
  (* keep *) nor3 u226 (.b(n186), .a(n53), .Y(\g$237 ), .c(w_65));
  (* keep *) nand3 U_188 (.c(\n.76 ), .Y(n199), .a(w_193), .b(\g$197 ));
  and3 U_260 (.a(e10[1]), .b(\n.269 ), .c(e7[1]), .O(\n.271 )); /* a comment */
  and2 u94 (.a(n90), .O(\g$105 ), .b(n100));
  ao22 \inst$60  (.O(\n.71 ), .c(1'b1), .a(\g$34 ), .d(\g$25 ), .b(n39));
  assign e5 = \n.254 ; /* a comment */
  maj3 \inst$257  (.b(n267), .c(n264), .a(\g$201 ), .O(\n.268 )); /* a comment */
  aoi21 u128 (.c(\n.135 ), .Y(\n.139 ), .a(\g$93 ), .b(w_137)); /* a comment */
  (* keep *) mix6 u131 (.c(e19[4]), .a(\g$118 ), .b(w_137), .f(\n.139 ), .O(\n.142 ), .d(\n.104 ), .e(\g$136 ));
  assign e14[11] = w_259;
  oai21 u175 (.c(1'b0), .a(\n.179 ), .b(w_185), .Y(n186));  // a comment
  (* keep *) aoi22 u272 (.b(\g$275 ), .Y(w_283), .c(\g$277 ), .d(\n.269 ), .a(\n.272 ));
  mux2 \inst$105  (.a(\g$105 ), .O(\n.116 ), .b(\n.104 ), .s(w_114)); /* a comment */
  (* keep *) or4 \inst$228  (.O(\n.239 ), .c(e10[2]), .d(e9), .b(\n.229 ), .a(w_91));
  or3 U_155 (.b(e19[7]), .c(\g$101 ), .O(w_166), .a(n159));
  xnor2 \inst$50  (.a(\n.60 ),
      .O(\g$61 ), .b(w_57));
  xnor2 U_258 (.O(\n.269 ), .b(t3[5]), .a(w_260)); /* a comment */
  nor2 \inst$121  (.b(w_28), .Z(n132), .a(x0));  // a comment
  assign e22[6] = \g$197 ;
  buf u12 (.Y(\n.23 ), .a(t3[6]));
  aoi21 U_282 (.c(\g$27 ), .a(n284), .b(x2), .Y(\n.293 )); /* a comment */
  mux2 U_239 (.b(\g$153 ), .O(w_250), .a(e10[1]), .s(e2));
  xor3 u200 (.O(\n.211 ),
      .b(\n.14 ), .a(\g$174 ), .c(e14[9]));
  andn2 \inst$17  (.b(w_22), .O(w_28), .a(\g$24 ));
  (* keep *) xor3 U_199 (.a(n80), .O(\n.210 ), .b(n198), .c(\g$201 ));  // a comment
  ao222 \inst$68  (.a(\x1[1] ), .b(\n.76 ), .O(w_79), .d(\n.72 ), .c(w_43), .f(t0), .e(n73));
  xor4 u109 (.c(w_114), .b(e18), .d(\n.116 ), .a(\g$50 ), .O(w_120));
  ao222 u153 (.O(\g$164 ), .d(\n.163 ), .f(e10[0]), .c(n159), .b(x2), .e(\g$68 ), .a(\g$161 ));
endmodule
