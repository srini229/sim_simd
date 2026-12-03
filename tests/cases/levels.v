// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
module \case$1  (x0, x1, x2, x3, x4, x5, x6, x7, x8, x9, x10, x11, x12, x13, e0, e1, e2, e3, e4);
  wire n41;
  wire w_22; /* a comment */
  wire n96;  // a comment
  wire w_59;  // a comment
  wire w_185;
  wire w_194; /* a comment */
  wire n330;  // a comment
  wire n215; /* a comment */
  wire n209;  // a comment
  wire n244;
  wire w_36;
  wire n26;  // a comment
  wire w_470;
  wire n405;
  wire w_480;  // a comment
  wire w_434; /* a comment */
  wire n407;  // a comment
  wire w_271;
  wire n67;
  wire w_290;  // a comment
  wire w_69;
  wire n225;
  wire w_483;
  wire w_84; /* a comment */
  wire n145;
  wire w_113;
  wire w_299;
  wire t1;
  input [2:0] x1;
  wire w_375;
  wire n347;
  wire w_364;  // a comment
  wire w_517;  // a comment
  wire n349; /* a comment */
  input wire x6, x7, x8; /* a comment */
  wire w_189;
  wire n505;
  wire w_381;
  wire n469;
  wire n503;
  wire n422;  // a comment
  wire w_495;
  input x9, x10, x11; /* a comment */
  output signed [0:0] e0;  // a comment
  input x13;  // a comment
  wire n219; /* a comment */
  input x0;  // a comment
  wire w_471;  // a comment
  wire n266;
  wire w_421;
  wire w_50;
  wire w_263;
  wire w_331;  // a comment
  wire w_222;
  wire n72;
  wire w_412;
  wire w_477; /* a comment */
  wire n404;  // a comment
  wire signed [0:2] t0;
  input wire signed [2:1] x5;
  input x4; /* a comment */
  output [1:0] e1;
  wire n394;
  wire n372;
  wire n73;
  wire n236;
  input wire [1:2] x3;  // a comment
  wire w_230;
  wire n321;
  wire n105;
  wire w_56;
  wire w_54;  // a comment
  wire n99; /* a comment */
  wire w_172;
  wire n277;
  wire n91; /* a comment */
  wire w_284;
  wire w_388;
  wire w_464; /* a comment */
  wire w_180; /* a comment */
  wire w_32;
  input [0:2] x12;  // a comment
  wire n239;
  wire w_126;
  wire w_141;
  wire w_231;
  wire w_374;
  wire n415; /* a comment */
  wire w_472;
  wire n342;
  wire n488;
  wire w_439;
  wire w_76;
  wire n124; /* a comment */
  wire w_81;
  wire w_200;
  wire n409;
  wire n443;
  wire w_192;
  wire n345;
  wire w_400;
  wire w_399; /* a comment */
  wire n237;
  wire n243;
  output wire e2, e3;
  wire w_408;  // a comment
  input x2;
  wire w_48;  // a comment
  wire w_256;
  output [2:0] e4; /* a comment */
  wire n152;
  wire n169; /* a comment */
  wire w_392;
  wire w_252;
  wire n410;  // a comment
  wire w_319;
  wire n273;
  wire w_432;
  (* keep *) mix6 u81 (.f(\g$90 ), .b(w_100), .d(w_94), .c(\g$49 ), .O(\n.101 ), .a(\n.92 ), .e(x4));
  oai22 u260 (.d(\n.258 ), .Y(\g$280 ), .a(\g$262 ), .b(\g$254 ), .c(n273));  // a comment
  (* keep *) xor4 \inst$458  (.d(\g$455 ), .c(w_470), .a(\g$476 ), .b(\n.475 ), .O(\n.478 ));  // a comment
  or4 u199 (.d(w_214), .c(n217), .O(n219), .a(\g$212 ), .b(w_190)); /* a comment */
  buf U_435 (.a(\n.444 ), .Y(\g$455 ));  // a comment
  mix6 u369 (.O(\n.389 ), .b(\n.385 ), .d(\g$370 ), .e(n386), .a(\g$366 ), .f(w_375), .c(x11));
  (* keep *) buf U_270 (.a(n266), .Y(w_290));
  maj3 u491 (.O(\n.511 ),
      .b(w_489), .a(n499), .c(w_486)); /* a comment */
  or3 u52 (.b(n44), .a(\n.63 ), .O(n72), .c(w_51));
  muxb U_135 (.Z(\g$155 ), .s(\n.138 ), .\d[1] (\n.154 ), .\d[0] (1'b0));  // a comment
  tie0 U_10 (.O(\n.30 ));
  (* keep *) or2 U_129 (.O(w_149),
      .b(w_141), .a(n135));
  oai22 \inst$459  (.c(w_383), .b(\g$473 ), .d(\n.213 ), .a(\g$474 ), .Y(\n.479 ));
  (* keep *) or3 \inst$433  (.c(\n.447 ), .a(w_423), .b(\g$451 ), .O(w_453));  // a comment
  xor3 u278 (.c(n273), .a(\g$269 ), .b(w_200), .O(w_298));
  aoi21 \inst$222  (.a(1'b0), .Y(n242), .b(n232), .c(w_231));
  or3 u217 (.c(n219), .a(w_227), .b(\n.228 ), .O(n237));
  orn2 u455 (.O(\n.475 ), .b(n454), .a(n468));
  xor3 u450 (.O(w_470), .c(n468), .b(n237), .a(\g$452 ));
  xor2 u424 (.a(n415), .b(w_433), .O(\n.444 ));
  aoi21 u51 (.c(\g$53 ), .b(x2), .Y(\n.71 ), .a(\g$25 ));
  maj3 U_340 (.c(w_32), .a(\n.234 ), .b(n357), .O(\n.360 ));
  (* keep *) inv \inst$375  (.a(w_387), .O(w_395));  // a comment
  (* keep *) xor4 U_186 (.O(\n.206 ), .c(n123), .b(\n.202 ), .a(w_50), .d(n195));  // a comment
  andn2 U_79 (.b(\g$70 ), .O(n99), .a(x11));
  (* keep *) aoi21 U_468 (.b(\g$462 ), .Y(n488), .c(w_472), .a(w_463)); /* a comment */
  assign \g$129  = 1'b0;
  (* keep *) nand2 u377 (.a(\g$370 ), .b(\n.368 ), .Y(n397));
  and3 \inst$299  (.c(\g$300 ), .b(\n.315 ), .O(w_319), .a(\g$297 ));  // a comment
  xor2 U_255 (.O(\g$275 ), .a(\g$269 ), .b(w_271));
  (* keep *) aoi21 \inst$495  (.c(\n.514 ), .a(e2), .b(n488), .Y(\n.515 ));
  (* keep *) mux2 u76 (.b(\g$39 ),
      .O(n96), .s(\g$70 ), .a(n67)); /* a comment */
  and4 u467 (.a(\g$485 ), .d(\n.460 ), .O(n487), .b(\n.475 ), .c(\n.467 )); /* a comment */
  (* keep *) nand3 u26 (.c(\g$24 ), .Y(\g$46 ), .b(\g$39 ), .a(x11));
  buf u416 (.a(\g$417 ), .Y(\g$436 ));
  maj3 u482 (.a(e1[1]), .c(\g$474 ), .O(e2), .b(\g$485 ));
  (* keep *) nand2 \inst$432  (.b(\g$428 ), .Y(\g$452 ), .a(w_298));
  (* keep *) xor3 U_147 (.b(\n.140 ), .O(\g$167 ), .a(w_84), .c(n145));
  and2 U_350 (.b(\n.71 ), .O(\g$370 ), .a(\g$191 ));
  and2 U_88 (.b(w_84),
      .a(\n.30 ), .O(\n.108 )); /* a comment */
  orn2 u106 (.O(w_126), .a(w_100), .b(\n.104 ));
  nand2 \inst$404  (.b(\g$398 ), .a(n415), .Y(\g$424 ));  // a comment
  tie0 \inst$422  (.O(\n.442 )); /* a comment */
  and3 \inst$415  (.a(w_421), .c(w_416), .O(\g$435 ), .b(\n.418 )); /* a comment */
  (* keep *) xor3 \inst$137  (.c(\n.133 ), .b(\n.154 ), .O(\n.157 ), .a(n152)); /* a comment */
  oai21 \inst$117  (.c(\n.130 ),
      .b(1'b1), .Y(\n.137 ), .a(\g$107 ));
  and2 u90 (.a(\n.101 ), .b(w_81), .O(\n.110 ));
  mux2 \inst$352  (.b(n349), .s(n244), .a(\n.353 ), .O(n372)); /* a comment */
  oai22 \inst$386  (.Y(n406), .c(w_387), .d(w_381), .b(\n.339 ), .a(\g$127 ));  // a comment
  xor3 \inst$410  (.c(w_423), .b(n410), .O(n430), .a(\n.419 )); /* a comment */
  buf u226 (.Y(\n.246 ), .a(n244));
  (* keep *) or3 u173 (.c(\n.182 ), .b(\n.163 ), .a(1'b0), .O(\n.193 ));
  xnor2 u127 (.O(\g$147 ), .a(w_118), .b(w_126));
  nand3 \inst$101  (.b(n95), .c(1'b1), .Y(w_121), .a(\g$103 ));  // a comment
  (* keep *) nor3 \inst$330  (.a(\g$267 ),
      .c(\g$326 ), .Y(n350), .b(1'b0));
  (* keep *) nand2 u249 (.a(1'b0), .b(n44), .Y(\g$269 ));
  and3 u250 (.b(n249), .a(x1[0]), .O(n270), .c(\g$268 ));  // a comment
  (* keep *) andn2 u139 (.O(\n.159 ), .a(\n.138 ), .b(1'b1));  // a comment
  or4 U_353 (.c(\g$370 ), .a(\g$365 ), .d(n356), .b(\n.371 ), .O(\g$373 )); /* a comment */
  xnor2 u86 (.O(\n.106 ), .b(w_78), .a(w_76));
  or3 \inst$154  (.O(\g$174 ), .c(w_172), .a(\g$173 ), .b(\n.150 ));
  (* keep *) or2 U_83 (.O(\g$103 ), .b(n99), .a(n96));
  (* keep *) xor2 \inst$494  (.b(w_491), .a(w_492), .O(\n.514 ));  // a comment
  oai22 U_61 (.a(n33), .b(\g$68 ), .c(n73), .d(\n.61 ), .Y(w_81));  // a comment
  orn2 U_440 (.O(\n.460 ),
      .a(n441), .b(\n.447 ));
  (* keep *) or2 u179 (.b(w_181), .a(\n.171 ), .O(\g$199 ));
  orn2 u73 (.a(\g$85 ), .b(\n.77 ), .O(\g$93 )); /* a comment */
  inv u131 (.O(w_151),
      .a(\n.130 )); /* a comment */
  and3 U_354 (.c(\g$369 ),
      .b(\g$370 ), .a(w_344), .O(w_374));
  nor3 \inst$55  (.b(n55), .a(n58), .c(w_56), .Y(\n.75 ));
  xor2 \inst$400  (.b(\n.202 ), .a(\n.402 ), .O(w_420));  // a comment
  maj3 \inst$1  (.a(x1[2]), .O(\n.21 ), .b(x5[2]), .c(x2));
  or4 u182 (.c(\n.198 ),
      .a(w_172), .O(\n.202 ), .b(\n.177 ), .d(w_190)); /* a comment */
  (* keep *) or4 U_38 (.d(\g$47 ), .a(w_32), .c(w_51), .O(n58), .b(\g$46 )); /* a comment */
  (* keep *) and2 \inst$62  (.a(\n.77 ),
      .b(\n.65 ), .O(n82));
  assign n195 = 1'b0;
  nor3 \inst$394  (.c(n225), .Y(\g$414 ), .b(\g$401 ), .a(\n.43 ));  // a comment
  xor2 u172 (.b(\g$167 ), .O(w_192), .a(n95));
  ao222 U_39 (.b(t0[2]), .d(t0[0]), .a(n44), .e(\g$52 ), .f(n45), .O(w_59), .c(\g$46 )); /* a comment */
  (* keep *) oai21 \inst$309  (.a(\n.328 ),
      .b(\g$254 ), .Y(\n.329 ), .c(\g$300 ));
  orn2 \inst$41  (.b(\g$39 ),
      .O(\n.61 ), .a(n55));
  aoi22 \inst$82  (.d(n88), .b(\n.65 ), .Y(\n.102 ), .a(w_98), .c(n95));
  nor2 \inst$271  (.a(\g$267 ), .b(\g$264 ), .Z(n291));
  and2 \inst$59  (.O(\g$79 ), .b(\n.23 ), .a(w_50));
  nor2 u221 (.a(n235), .Z(\n.241 ), .b(w_230));
  (* keep *) oai21 U_448 (.c(\g$462 ), .a(\n.438 ), .b(n440), .Y(n468));
  mux2 u339 (.s(w_334), .O(\g$359 ), .b(\n.346 ), .a(\n.329 ));
  andn2 u365 (.a(\g$359 ),
      .b(n377), .O(\n.385 ));
  nand3 u472 (.Y(w_492), .a(\n.484 ), .b(\g$485 ), .c(n465));
  xor4 \inst$321  (.c(w_331), .O(\n.341 ), .b(\n.329 ), .d(\g$337 ), .a(w_319));
  (* keep *) xnor2 \inst$388  (.b(n407), .a(1'b0), .O(w_408));  // a comment
  (* keep *) ao222 U_12 (.d(x12[2]), .b(x2), .c(x1[2]), .a(\g$24 ), .f(t1), .e(\n.30 ), .O(w_32));
  oai22 u202 (.Y(w_222), .c(w_216), .a(n221), .b(1'b0), .d(\n.202 )); /* a comment */
  (* keep *) oai22 U_346 (.b(\n.360 ), .c(\n.351 ), .a(n354), .d(w_344), .Y(\g$366 ));
  xor4 u358 (.b(n356), .c(w_121), .a(\g$359 ), .d(n357), .O(w_378));  // a comment
  ao222 u248 (.d(\n.253 ), .b(n243), .e(\n.241 ), .O(\g$268 ), .c(\n.258 ), .f(n249), .a(\n.260 ));
  ao22 \inst$30  (.c(\g$47 ), .b(x6), .O(w_50), .d(x1[0]), .a(w_48)); /* a comment */
  assign n55 = 1'b0;
  mix6 \inst$441  (.c(\n.460 ), .a(n443), .e(\n.445 ), .b(w_434), .O(\g$461 ), .d(\n.438 ), .f(w_439));  // a comment
  and3 U_277 (.b(n270), .a(w_180), .O(\g$297 ), .c(w_290));
  xnor2 U_267 (.O(w_287), .b(\g$262 ), .a(w_279));  // a comment
  oai21 U_168 (.Y(\g$188 ), .b(w_165), .a(n160), .c(1'b1));
  and4 U_244 (.b(n261), .d(\n.234 ), .a(w_252), .O(\g$264 ), .c(\g$147 ));
  andn2 \inst$328  (.O(w_348), .a(w_318), .b(n332));
  or4 U_327 (.c(w_331), .O(n347), .b(w_318), .a(\n.119 ), .d(\n.346 )); /* a comment */
  orn2 \inst$7  (.b(x8), .a(x7), .O(\g$27 ));
  (* keep *) mux4 u161 (.s1(\g$153 ), .b(\n.171 ), .d(\g$156 ), .s0(\n.163 ), .O(w_181), .c(\g$168 ), .a(\g$158 ));  // a comment
  or4 \inst$296  (.b(w_48), .c(w_301), .d(w_290), .O(\g$316 ), .a(n169));
  oai22 u466 (.d(w_179), .Y(w_486), .a(\n.478 ), .b(w_472), .c(\n.460 )); /* a comment */
  (* keep *) xor2 U_261 (.O(\g$281 ),
      .a(\g$280 ), .b(\g$257 ));  // a comment
  mix6 u402 (.c(w_420), .a(w_165), .f(n394), .b(n407), .d(w_151), .e(w_392), .O(n422));
  aoi21 u252 (.b(\g$262 ), .Y(\g$272 ), .a(\g$264 ), .c(\n.260 ));  // a comment
  nand2 U_395 (.Y(n415), .b(\g$398 ), .a(\g$413 ));
  (* keep *) mix6 U_476 (.a(n349), .O(n496), .c(\n.475 ), .b(w_491), .d(\g$476 ), .f(\n.163 ), .e(w_486));  // a comment
  and3 \inst$465  (.a(\n.475 ), .O(\g$485 ), .c(w_470), .b(n459));
  (* keep *) andn2 \inst$229  (.a(n215),
      .b(\n.224 ), .O(n249));  // a comment
  maj3 u242 (.c(n242),
      .a(\n.241 ), .b(w_256), .O(\g$262 ));
  (* keep *) oai21 \inst$498  (.c(w_500),
      .a(\n.490 ), .Y(\g$518 ), .b(1'b1)); /* a comment */
  xor3 U_304 (.b(\g$316 ), .c(\n.315 ), .O(n324), .a(\g$314 )); /* a comment */
  (* keep *) xnor2 u189 (.O(n209), .a(\n.198 ), .b(w_121));  // a comment
  (* keep *) orn2 \inst$414  (.O(w_434), .a(\g$396 ), .b(w_423));
  and4 \inst$180  (.a(w_179), .O(w_200), .b(w_183), .c(\g$79 ), .d(\n.198 ));  // a comment
  mux4 u45 (.b(w_51), .a(w_36), .d(\g$38 ), .s1(\g$39 ), .s0(n58), .c(w_50), .O(\n.65 ));
  aoi22 u301 (.d(\g$303 ), .b(\n.308 ), .c(w_279), .Y(n321), .a(w_292));
  mix6 \inst$25  (.O(n45), .f(t0[0]), .a(\g$27 ), .c(\g$38 ), .d(x11), .e(\n.30 ), .b(\n.23 ));
  xnor2 U_439 (.O(n459),
      .a(w_434), .b(\g$457 )); /* a comment */
  nor3 u373 (.b(\g$365 ), .c(\n.368 ), .a(\g$68 ), .Y(n393));
  orn2 \inst$15  (.O(n35), .b(t0[1]), .a(x1[0]));  // a comment
  (* keep *) muxb U_324 (.Z(w_344), .s(\n.328 ), .\d[0] (\g$314 ), .\d[1] (\n.322 ));  // a comment
  and2 U_148 (.b(w_162), .a(w_166), .O(\g$168 ));
  muxb u203 (.s(n221),
      .\d[1] (w_222), .\d[0] (w_36), .Z(\g$223 ));
  ao222 U_478 (.O(e1[1]),
      .b(w_486), .a(n469), .f(w_491), .d(n361), .e(\n.253 ), .c(w_471));
  inv U_401 (.a(\g$83 ), .O(w_421)); /* a comment */
  mix6 U_285 (.d(w_286),
      .b(w_166), .e(\g$275 ), .a(n277), .f(\g$281 ), .O(\n.305 ), .c(w_279));
  andn2 u363 (.a(n357),
      .b(\g$267 ), .O(w_383));
  or3 u417 (.O(\n.437 ),
      .c(\n.418 ), .b(\g$414 ), .a(\n.346 ));  // a comment
  nor2 U_115 (.a(\g$107 ), .Z(n135), .b(\n.133 ));
  (* keep *) ao22 \inst$235  (.c(\n.228 ), .O(w_255), .a(n243), .b(1'b1), .d(\g$254 ));  // a comment
  maj3 \inst$98  (.c(\g$90 ),
      .O(w_118), .b(n96), .a(w_114));  // a comment
  mux2 u383 (.a(\g$164 ), .s(w_399), .b(w_287), .O(\g$403 ));
  (* keep *) tie1 u434 (.O(n454));  // a comment
  oai22 u93 (.Y(w_113), .c(\g$107 ), .d(n111), .a(n105), .b(n97));
  orn2 \inst$392  (.a(n393), .b(\n.385 ), .O(w_412));
  ao222 \inst$427  (.a(\g$417 ), .b(w_423), .e(\g$272 ), .d(\g$425 ), .c(n441), .f(w_421), .O(\n.447 ));
  oai22 u13 (.c(x10), .b(\n.31 ), .d(w_22), .a(x11), .Y(n33));
  (* keep *) or2 u279 (.O(w_299), .b(w_98), .a(n35));
  and4 U_123 (.a(\n.138 ), .b(\g$131 ), .d(n142), .O(\n.143 ), .c(\g$115 ));
  (* keep *) inv \inst$399  (.O(\n.419 ), .a(\g$396 ));
  or4 \inst$367  (.c(n377), .d(w_252), .a(\g$265 ), .b(\n.171 ), .O(w_387));  // a comment
  tie1 \inst$119  (.O(\g$139 ));
  and4 u232 (.b(1'b1), .d(n249), .a(n215), .c(w_238), .O(w_252));
  (* keep *) nand2 U_275 (.a(w_284), .Y(\g$295 ), .b(n266));
  (* keep *) and3 \inst$162  (.O(\n.182 ), .a(x11), .c(w_165), .b(\n.154 ));
  (* keep *) andn2 u157 (.O(\n.177 ), .b(n176), .a(\g$170 ));  // a comment
  mux2 u412 (.O(w_432), .a(n409), .b(\n.104 ), .s(\g$428 ));  // a comment
  mix6 U_29 (.a(\g$46 ), .d(w_36), .b(\n.30 ), .c(w_22), .f(n26), .e(n35), .O(\g$49 ));
  and4 \inst$460  (.b(\g$457 ), .O(w_480), .c(\g$452 ), .d(w_463), .a(\g$473 ));
  and2 U_305 (.b(\n.315 ), .a(\g$316 ), .O(\n.325 ));  // a comment
  or3 U_194 (.c(\n.198 ), .O(w_214), .a(\g$184 ), .b(\g$199 ));  // a comment
  (* keep *) xor2 U_240 (.b(n44), .a(w_231), .O(\n.260 )); /* a comment */
  nand3 \inst$11  (.Y(\n.31 ),
      .b(x11), .c(t0[0]), .a(w_22)); /* a comment */
  aoi21 u251 (.b(\n.119 ), .Y(w_271), .c(\g$64 ), .a(\n.253 )); /* a comment */
  maj3 \inst$136  (.a(\g$127 ), .O(\g$156 ), .c(\g$147 ), .b(1'b1));
  aoi22 u318 (.b(w_317), .d(n311), .Y(\g$338 ), .c(\g$335 ), .a(\g$327 ));
  tie0 u50 (.O(\g$70 ));
  xor3 \inst$36  (.O(w_56), .b(w_54), .c(w_51), .a(w_50));  // a comment
  mux2 \inst$486  (.O(n506),
      .b(w_480), .s(w_489), .a(n465)); /* a comment */
  (* keep *) oai22 \inst$313  (.Y(\g$333 ), .b(w_318), .a(n330), .d(w_317), .c(\g$326 ));
  nand2 U_58 (.Y(w_78),
      .b(\x3[1] ), .a(\t0[0] )); /* a comment */
  (* keep *) or4 \inst$314  (.c(\g$326 ),
      .b(\n.328 ), .d(\n.43 ), .O(w_334), .a(\g$333 ));
  (* keep *) buf \inst$197  (.a(w_189),
      .Y(n217));
  muxb \inst$224  (.\d[1] (w_227),
      .Z(n244), .\d[0] (w_214), .s(\g$229 )); /* a comment */
  oai22 u266 (.Y(w_286), .c(\n.278 ), .b(n266), .a(\n.259 ), .d(\g$269 ));
  (* keep *) aoi22 u184 (.Y(w_204), .d(\n.178 ), .c(\g$188 ), .a(\n.101 ), .b(\n.193 ));  // a comment
  (* keep *) and3 \inst$323  (.a(w_126),
      .c(\g$337 ), .O(w_343), .b(w_334));  // a comment
  nand3 \inst$140  (.a(\g$158 ), .b(\n.143 ), .Y(n160), .c(x0));  // a comment
  and3 U_359 (.a(t0[0]), .c(\g$369 ), .O(\g$379 ), .b(\n.150 ));  // a comment
  (* keep *) inv U_108 (.a(\n.102 ), .O(\g$128 )); /* a comment */
  (* keep *) inv \inst$360  (.a(\g$366 ),
      .O(\g$380 )); /* a comment */
  xor3 \inst$409  (.b(n422), .a(n354), .O(\g$429 ), .c(n410));
  (* keep *) or3 u342 (.O(\n.362 ), .c(\n.340 ), .a(w_189), .b(w_113));
  andn2 \inst$378  (.O(\g$398 ), .b(w_392), .a(w_383));
  (* keep *) buf u319 (.Y(\n.339 ),
      .a(\g$327 ));
  (* keep *) nand3 \inst$138  (.c(n135), .b(\n.134 ), .Y(\g$158 ), .a(\g$79 ));
  (* keep *) nand2 U_425 (.b(w_416),
      .Y(\n.445 ), .a(\g$435 ));
  (* keep *) and4 U_470 (.a(w_463), .c(w_471), .b(\g$474 ), .O(\n.490 ), .d(w_477));
  ao22 \inst$155  (.a(\g$153 ), .b(\g$164 ), .c(\g$168 ), .d(\g$155 ), .O(\g$175 )); /* a comment */
  andn2 u95 (.O(\g$115 ), .a(w_114), .b(n26));  // a comment
  andn2 \inst$406  (.b(w_423), .O(\g$426 ), .a(\g$265 ));  // a comment
  nor2 U_484 (.Z(\n.504 ),
      .a(w_84), .b(\g$474 ));  // a comment
  nor2 \inst$65  (.a(n60),
      .b(\g$64 ), .Z(\g$85 ));
  (* keep *) buf U_170 (.Y(w_190), .a(w_59)); /* a comment */
  (* keep *) xor4 \inst$351  (.a(w_344), .O(\n.371 ), .b(\n.197 ), .c(n321), .d(\n.351 ));  // a comment
  (* keep *) inv U_295 (.a(1'b1), .O(\n.315 ));
  mix6 \inst$16  (.a(x9), .O(w_36), .c(x1[1]), .b(\n.23 ), .e(x4), .f(\g$24 ), .d(n35));
  (* keep *) or4 u376 (.a(\g$366 ), .b(\g$326 ), .d(\g$380 ), .c(\n.382 ), .O(\g$396 ));
  xnor2 u219 (.O(n239), .a(n209), .b(w_226));
  maj3 U_120 (.a(w_126), .b(n135), .O(\n.140 ), .c(n55));
  (* keep *) or2 U_264 (.b(\g$281 ), .a(n277), .O(w_284));
  and3 U_325 (.a(w_344), .c(w_319), .b(\n.21 ), .O(n345));  // a comment
  orn2 U_308 (.O(\n.328 ), .a(w_299), .b(n311));  // a comment
  (* keep *) muxb \inst$183  (.Z(w_203), .\d[1] (\n.177 ), .s(\n.197 ), .\d[0] (\g$173 )); /* a comment */
  (* keep *) nand3 U_430 (.b(\n.445 ),
      .c(w_420), .Y(n450), .a(\g$313 ));  // a comment
  (* keep *) ao22 u91 (.O(n111), .c(\n.101 ), .a(\n.87 ), .d(\g$90 ), .b(\g$85 ));  // a comment
  aoi21 u447 (.b(n449), .a(\n.376 ), .Y(\n.467 ), .c(n459));
  nor3 \inst$245  (.Y(\g$265 ), .c(n250), .b(n236), .a(\n.259 ));
  and2 U_287 (.O(\n.307 ), .b(\g$295 ), .a(\g$285 ));
  oai22 \inst$43  (.Y(\n.63 ),
      .b(w_59), .c(w_32), .a(\n.61 ), .d(1'b1)); /* a comment */
  (* keep *) ao22 U_390 (.O(n410), .a(\g$401 ), .c(n409), .b(w_400), .d(w_383));
  xnor2 u153 (.O(\g$173 ), .b(1'b0), .a(\g$103 ));
  or4 u114 (.d(\g$107 ), .c(w_121), .a(\n.66 ), .O(\n.134 ), .b(n111));  // a comment
  (* keep *) or3 u22 (.O(n42), .c(\g$27 ), .a(n35), .b(\g$24 )); /* a comment */
  aoi21 U_292 (.Y(\g$312 ), .c(n304), .a(\n.305 ), .b(\n.308 ));
  (* keep *) mix6 u207 (.a(\n.224 ), .d(\g$64 ), .O(w_227), .e(1'b1), .f(\g$188 ), .b(\n.213 ), .c(n225));
  or2 \inst$211  (.a(n221), .b(n217), .O(w_231));  // a comment
  nor3 \inst$118  (.c(w_126), .a(\g$116 ), .Y(\n.138 ), .b(n109));  // a comment
  nand2 \inst$429  (.Y(n449), .a(w_421), .b(\g$435 )); /* a comment */
  and2 u150 (.O(\g$170 ), .a(\g$155 ), .b(\n.157 ));  // a comment
  and2 \inst$284  (.b(\g$283 ), .O(n304), .a(\g$285 ));
  buf U_237 (.Y(\g$257 ), .a(\g$247 ));
  mux4 U_53 (.b(\n.71 ), .a(w_54), .d(\g$46 ), .s0(\n.65 ), .c(\n.57 ), .s1(n67), .O(n73));
  maj3 u307 (.c(n324),
      .a(\n.71 ), .O(\g$327 ), .b(\g$314 ));
  and2 u294 (.O(\g$314 ), .a(\g$295 ), .b(w_284));  // a comment
  maj3 u398 (.O(\n.418 ),
      .a(n405), .b(\g$403 ), .c(n397));
  oai21 u496 (.c(\n.137 ), .a(\g$513 ), .b(n488), .Y(\n.516 ));
  mix6 U_497 (.a(n503), .f(w_196), .O(w_517), .b(\n.511 ), .d(w_508), .e(w_492), .c(\n.104 ));
  (* keep *) nand3 u356 (.Y(\n.376 ), .c(w_375), .a(\n.362 ), .b(w_374));
  xor3 \inst$85  (.b(\n.75 ), .c(n96), .O(n105), .a(\n.71 ));
  nor2 U_236 (.Z(w_256), .b(w_226), .a(w_230));  // a comment
  or2 u24 (.a(\g$25 ), .O(n44), .b(x1[2]));  // a comment
  and2 \inst$387  (.a(w_383), .O(n407), .b(n377));
  inv \inst$56  (.O(w_76),
      .a(n60));  // a comment
  xor4 \inst$193  (.O(\n.213 ),
      .c(w_204), .a(w_196), .b(w_190), .d(\g$199 ));
  or3 u47 (.b(x3[2]), .c(w_56), .a(\n.61 ), .O(n67));
  (* keep *) aoi22 u451 (.c(\g$462 ), .b(\g$90 ), .a(n67), .d(w_463), .Y(w_471));
  orn2 u283 (.O(\g$303 ), .a(n288), .b(w_293)); /* a comment */
  or4 u225 (.b(\g$229 ), .c(1'b0), .O(w_245), .d(n235), .a(t1));
  muxb \inst$493  (.\d[1] (n97), .s(n506), .\d[0] (\g$510 ), .Z(\g$513 ));
  mux4 U_158 (.b(w_98), .s0(\g$155 ), .d(\n.163 ), .s1(\n.150 ), .a(\g$170 ), .O(\n.178 ), .c(\n.177 ));  // a comment
  (* keep *) and3 U_405 (.a(n406), .b(\g$401 ), .O(\g$425 ), .c(n422));
  ao222 u300 (.a(\g$300 ), .d(w_252), .b(w_298), .O(n320), .f(\n.308 ), .c(n176), .e(\g$312 ));
  assign e1[0] = \g$518 ; /* a comment */
  ao222 \inst$464  (.a(\n.133 ), .O(\n.484 ), .f(n465), .b(n459), .d(\g$462 ), .c(\g$326 ), .e(\g$455 ));
  oai21 U_215 (.a(n209), .b(\n.224 ), .c(\t0[2] ), .Y(n235));
  (* keep *) and3 U_413 (.O(w_433), .c(\n.418 ), .a(x7), .b(\n.411 ));  // a comment
  (* keep *) xor4 u364 (.d(w_378), .c(n311), .O(w_384), .a(\g$359 ), .b(n356));
  nand3 \inst$336  (.Y(n356), .b(n350), .c(\n.329 ), .a(n332));
  muxb \inst$63  (.s(\g$53 ), .Z(\g$83 ), .\d[0] (w_78), .\d[1] (n72));
  (* keep *) andn2 \inst$379  (.b(\g$373 ), .a(n372), .O(w_399));
  mix6 u408 (.d(w_292),
      .e(\g$425 ), .a(\n.411 ), .c(n410), .b(w_416), .f(\g$401 ), .O(\g$428 ));
  assign w_279 = 1'b1;
  mux2 U_0 (.O(t1), .s(x1[0]), .b(x10), .a(x5[2]));
  or3 u122 (.c(n125), .O(n142), .b(x7), .a(w_121)); /* a comment */
  or4 U_407 (.d(n410),
      .c(\g$426 ), .O(\n.427 ), .a(n243), .b(\g$417 ));
  oai22 U_349 (.d(w_112), .c(w_344), .b(n345), .Y(\g$369 ), .a(n239));
  (* keep *) aoi21 u291 (.c(w_286), .Y(n311), .a(\g$295 ), .b(1'b0));
  nor3 \inst$31  (.Y(w_51), .b(\n.21 ), .a(n44), .c(w_36));
  aoi21 \inst$329  (.Y(n349),
      .c(\g$337 ), .b(n321), .a(w_344)); /* a comment */
  oai22 u490 (.d(\g$493 ), .a(e2), .c(\n.497 ), .Y(\g$510 ), .b(e4[0]));
  ao22 u322 (.O(n342), .b(\g$312 ), .c(\n.307 ), .a(w_331), .d(w_299)); /* a comment */
  (* keep *) xnor2 U_166 (.a(\n.163 ), .b(\g$184 ), .O(w_186)); /* a comment */
  mux4 \inst$289  (.s1(\n.307 ), .b(n152), .c(w_301), .a(n304), .s0(\n.296 ), .d(\g$281 ), .O(\n.309 ));
  muxb U_144 (.\d[1] (w_84),
      .s(1'b0), .Z(\g$164 ), .\d[0] (w_136));  // a comment
  and2 u96 (.a(\g$90 ), .b(w_94), .O(\g$116 ));
  or2 u312 (.O(n332), .b(n323), .a(\n.315 ));
  (* keep *) tie0 U_156 (.O(n176));
  (* keep *) mix6 u445 (.c(n449), .d(\g$446 ), .O(n465), .f(n441), .a(w_439), .e(\n.447 ), .b(\n.133 ));  // a comment
  and2 U_239 (.a(w_196), .O(\n.259 ), .b(n235));
  ao222 U_192 (.a(x1[1]), .b(\n.193 ), .d(\n.30 ), .O(\g$212 ), .e(w_196), .c(w_203), .f(\n.202 ));
  or3 u461 (.a(n354), .b(\g$473 ), .c(n321), .O(\n.481 ));
  orn2 \inst$209  (.b(w_226), .a(\g$64 ), .O(\g$229 ));
  aoi21 \inst$69  (.Y(\n.89 ),
      .c(\g$80 ), .b(n88), .a(\n.65 ));
  oai22 u489 (.c(x0), .d(w_113), .b(w_271), .a(n488), .Y(n509));
  maj3 u212 (.O(n232), .c(\n.202 ), .a(n33), .b(n221)); /* a comment */
  or4 \inst$230  (.b(w_84), .O(n250), .a(\g$49 ), .d(1'b1), .c(n232));  // a comment
  or3 U_389 (.c(w_399), .b(t1), .a(n404), .O(n409));
  mux4 U_33 (.s0(\n.23 ), .b(t0[0]), .a(n26), .d(w_51), .s1(w_22), .O(\g$53 ), .c(\g$38 ));
  maj3 u452 (.c(n469), .O(w_472), .b(w_464), .a(x1[0]));
  xnor2 \inst$436  (.O(n456), .a(\n.427 ), .b(\n.444 ));
  mux2 \inst$361  (.b(w_146), .s(\g$365 ), .a(n377), .O(w_381));  // a comment
  aoi22 u188 (.a(\n.206 ), .c(n41), .b(w_200), .d(\n.205 ), .Y(n208));
  assign n357 = 1'b1;
  xor2 \inst$149  (.a(\n.163 ), .b(\n.110 ), .O(n169));
  (* keep *) xnor2 \inst$18  (.a(\x3[1] ), .b(t0[0]), .O(\g$38 ));
  aoi22 U_66 (.c(\n.61 ), .a(\g$80 ), .Y(\g$86 ), .d(w_81), .b(\g$70 ));
  (* keep *) andn2 \inst$60  (.a(w_76),
      .b(\g$79 ), .O(\g$80 )); /* a comment */
  and4 u71 (.a(\n.65 ), .b(n72), .O(n91), .d(w_81), .c(x1[2]));
  (* keep *) nor2 U_362 (.a(\n.353 ), .Z(\n.382 ), .b(n111));
  mux2 \inst$102  (.s(\g$116 ), .a(\n.104 ), .O(\n.122 ), .b(w_121));
  nor2 \inst$177  (.b(w_192), .Z(\n.197 ), .a(n169));  // a comment
  xor3 \inst$381  (.c(w_384), .a(n397), .b(w_391), .O(\g$401 ));
  (* keep *) orn2 U_214 (.b(n217), .O(\n.234 ), .a(n215));
  inv U_68 (.O(n88), .a(\g$74 ));  // a comment
  (* keep *) xor3 U_80 (.a(\g$79 ), .b(n72), .c(\g$86 ), .O(w_100));
  or2 \inst$463  (.a(n459), .b(\n.475 ), .O(w_483));
  (* keep *) buf u297 (.a(\g$300 ), .Y(w_317)); /* a comment */
  or3 u132 (.O(n152), .c(\n.138 ), .a(1'b0), .b(\n.150 ));  // a comment
  or4 U_40 (.b(x1[0]),
      .O(n60), .d(w_36), .a(\g$27 ), .c(x3[1]));
  tie0 \inst$187  (.O(\g$207 ));  // a comment
  xor2 \inst$77  (.b(w_69), .a(n67), .O(n97)); /* a comment */
  (* keep *) mux2 U_253 (.b(\g$257 ), .O(n273), .s(n270), .a(w_165));
  (* keep *) nand3 U_78 (.Y(w_98), .b(w_84), .a(n88), .c(\g$70 ));
  and3 u2 (.c(x5[1]), .O(w_22), .a(x11), .b(x8));
  oai22 U_431 (.b(\g$428 ), .a(\n.431 ), .c(\g$426 ), .Y(\g$451 ), .d(n441));
  ao22 U_142 (.O(w_162), .c(w_36), .b(1'b0), .d(\n.154 ), .a(1'b0));  // a comment
  (* keep *) orn2 \inst$302  (.O(\n.322 ), .b(n321), .a(w_293));
  aoi22 u456 (.b(w_453), .Y(\g$476 ), .c(n468), .d(\n.475 ), .a(\g$451 ));
  (* keep *) ao222 \inst$310  (.b(\n.322 ), .f(\g$79 ), .a(\n.325 ), .c(\n.228 ), .d(n321), .O(n330), .e(w_318));  // a comment
  (* keep *) xor3 \inst$453  (.a(w_463), .O(\g$473 ), .c(w_472), .b(\g$452 )); /* a comment */
  and2 U_121 (.b(\g$131 ),
      .a(w_118), .O(w_141));  // a comment
  (* keep *) ao22 \inst$335  (.a(\g$333 ),
      .O(\g$355 ), .b(\n.325 ), .c(w_331), .d(\g$289 ));  // a comment
  nor2 u479 (.b(w_471), .a(\n.308 ), .Z(n499));
  (* keep *) nand3 U_163 (.Y(w_183), .a(w_114), .c(w_172), .b(\n.157 ));
  (* keep *) or3 U_57 (.a(w_59), .b(\n.66 ), .O(\n.77 ), .c(\g$49 ));
  oai22 u206 (.a(n208), .Y(w_226), .d(w_216), .c(\g$220 ), .b(n221));
  nand2 u421 (.b(\n.437 ), .a(w_420), .Y(n441));
  and3 u265 (.a(n273), .b(\g$268 ), .O(\g$285 ), .c(1'b1));
  (* keep *) xor2 U_145 (.a(\g$164 ), .O(w_165), .b(w_149));
  maj3 U_185 (.c(w_190), .b(\n.177 ), .a(\g$191 ), .O(\n.205 ));
  inv U_220 (.O(n240), .a(n217)); /* a comment */
  inv \inst$67  (.O(\n.87 ),
      .a(x12[2]));  // a comment
  oai22 u483 (.d(n499),
      .a(w_495), .c(\g$473 ), .b(w_483), .Y(n503));
  xnor2 u133 (.O(\g$153 ), .b(w_78), .a(n123)); /* a comment */
  ao22 \inst$34  (.b(w_22), .a(\n.30 ), .d(x8), .O(w_54), .c(n26));  // a comment
  buf u146 (.Y(w_166), .a(\n.159 ));
  (* keep *) nand3 U_280 (.b(\g$274 ), .a(w_293), .c(w_290), .Y(\g$300 )); /* a comment */
  orn2 u315 (.O(\g$335 ), .a(\g$327 ), .b(\g$326 ));
  buf u143 (.Y(\n.163 ), .a(\g$147 ));  // a comment
  oai21 u396 (.Y(w_416), .c(w_412), .a(n393), .b(n409));
  (* keep *) or2 u480 (.a(\n.475 ), .b(\n.490 ), .O(w_500));
  nand2 \inst$246  (.Y(n266), .a(n261), .b(\n.253 )); /* a comment */
  or4 u320 (.c(n330), .O(\n.340 ), .b(\g$335 ), .d(\n.322 ), .a(w_331));
  aoi21 u94 (.c(\n.57 ),
      .b(x5[2]), .Y(w_114), .a(\g$86 ));  // a comment
  or4 U_9 (.b(x10), .a(x4), .O(t0[0]), .c(x7), .d(x12[2]));  // a comment
  aoi22 U_473 (.c(w_463),
      .b(n488), .Y(\g$493 ), .a(\g$476 ), .d(n465)); /* a comment */
  (* keep *) oai21 u21 (.a(x6), .c(x10), .b(\g$27 ), .Y(n41));  // a comment
  aoi22 \inst$366  (.c(\g$379 ),
      .Y(n386), .d(\n.382 ), .b(n356), .a(w_298));  // a comment
  (* keep *) nand3 U_178 (.a(\g$170 ), .c(w_185), .Y(\n.198 ), .b(\n.193 ));
  xor2 u176 (.O(w_196), .a(\g$83 ), .b(\n.177 )); /* a comment */
  nor3 u418 (.b(w_78),
      .a(\g$425 ), .c(n215), .Y(\n.438 ));
  andn2 \inst$391  (.a(w_381), .O(\n.411 ), .b(\n.382 )); /* a comment */
  xor3 \inst$487  (.O(\n.507 ), .c(e1[1]), .a(w_317), .b(e2));
  xnor2 \inst$89  (.O(n109), .b(n91), .a(\g$93 ));
  muxb u164 (.Z(\g$184 ), .\d[1] (\n.157 ), .\d[0] (\n.178 ), .s(\n.177 ));  // a comment
  (* keep *) or2 U_216 (.a(w_231),
      .O(n236), .b(n210));
  aoi22 U_238 (.c(\g$254 ), .a(w_230), .b(w_186), .d(n249), .Y(\n.258 ));  // a comment
  (* keep *) nand3 U_49 (.c(n33), .Y(w_69), .a(\g$46 ), .b(n67));
  (* keep *) xnor2 \inst$3  (.b(x11), .a(\x12[2] ), .O(\n.23 )); /* a comment */
  buf \inst$333  (.Y(\n.353 ),
      .a(w_252));
  (* keep *) or2 u200 (.O(\g$220 ), .b(1'b0), .a(w_192));
  nor2 \inst$190  (.Z(n210), .a(w_181), .b(w_196));
  nand3 \inst$311  (.b(n321), .c(\n.329 ), .a(w_318), .Y(w_331)); /* a comment */
  or3 \inst$111  (.c(\n.130 ), .a(n105), .O(\g$131 ), .b(\n.110 )); /* a comment */
  (* keep *) or3 U_152 (.c(\g$155 ), .a(\g$153 ), .b(\n.157 ), .O(w_172));
  (* keep *) mux2 u488 (.b(\n.246 ), .a(w_491), .s(n487), .O(w_508));  // a comment
  nor3 U_423 (.c(n441), .a(n215), .Y(n443), .b(\g$429 ));
  (* keep *) oai21 u210 (.Y(w_230), .b(w_200), .a(\g$229 ), .c(\g$207 ));  // a comment
  nor3 U_44 (.Y(\g$64 ),
      .b(\g$39 ), .c(n58), .a(\n.61 ));  // a comment
  (* keep *) oai21 U_247 (.c(n145),
      .a(w_263), .Y(\g$267 ), .b(w_255));
  buf u213 (.a(w_214),
      .Y(\n.233 )); /* a comment */
  maj3 u99 (.O(\n.119 ), .c(\n.89 ), .a(1'b1), .b(w_50));  // a comment
  mix6 u437 (.a(\n.427 ), .f(w_439), .O(\g$457 ), .b(\g$417 ), .d(\g$455 ), .c(n440), .e(\g$429 ));
  (* keep *) nor2 \inst$191  (.a(\g$184 ),
      .Z(\g$211 ), .b(w_204));  // a comment
  mix6 U_411 (.a(w_194), .O(\n.431 ), .e(w_408), .f(n430), .c(\g$426 ), .d(\n.419 ), .b(n406));
  nand2 u171 (.a(w_180), .b(w_149), .Y(\g$191 ));
  assign n405 = 1'b1; /* a comment */
  aoi21 \inst$380  (.Y(w_400), .c(n393), .b(w_391), .a(n397));
  mix6 \inst$449  (.f(\g$461 ), .O(n469), .e(\n.448 ), .c(n468), .b(\n.442 ), .a(\n.445 ), .d(\g$455 ));  // a comment
  or4 u290 (.c(1'b1), .O(\g$310 ), .b(n288), .d(\g$295 ), .a(w_59));  // a comment
  (* keep *) or4 U_72 (.a(n55), .d(\g$85 ), .O(\n.92 ), .c(\g$74 ), .b(\g$64 ));
  buf u384 (.a(w_378),
      .Y(n404));
  nand3 \inst$419  (.a(w_433), .Y(w_439), .b(\n.427 ), .c(\g$425 ));
  aoi21 U_42 (.b(n55), .Y(\g$62 ), .a(w_36), .c(\g$46 ));
  or2 \inst$288  (.b(\g$289 ), .a(n95), .O(\n.308 )); /* a comment */
  xor3 U_481 (.O(e4[0]), .a(w_472), .c(n494), .b(w_245));  // a comment
  (* keep *) oai22 U_438 (.d(\g$455 ), .Y(\g$458 ), .b(n440), .a(\g$435 ), .c(\g$248 ));
  xor3 U_347 (.a(n352), .b(\n.351 ), .c(\n.341 ), .O(w_367));
  (* keep *) ao222 \inst$281  (.c(n291), .d(\g$297 ), .f(w_136), .a(\g$211 ), .e(\n.296 ), .b(\g$280 ), .O(w_301));
  muxb \inst$46  (.Z(\n.66 ), .s(\n.43 ), .\d[0] (1'b1), .\d[1] (\g$52 )); /* a comment */
  assign \e0[0]  = w_470;  // a comment
  maj3 u332 (.O(n352), .b(\g$338 ), .a(\g$333 ), .c(w_126));
  ao222 \inst$469  (.f(\g$462 ), .e(\n.467 ), .a(\g$485 ), .d(\n.460 ), .O(w_489), .b(\n.481 ), .c(w_470));
  oai21 \inst$5  (.b(w_22),
      .Y(\g$25 ), .c(x5[1]), .a(x9));
  nand3 u303 (.b(\n.309 ), .Y(n323), .a(\g$314 ), .c(\g$313 ));
  (* keep *) oai21 U_428 (.c(w_434), .Y(\n.448 ), .b(w_423), .a(\n.437 )); /* a comment */
  assign \n.171  = 1'b0;
  assign e3 = e4[2];
  ao222 u125 (.e(\g$27 ), .f(1'b1), .d(\g$131 ), .c(\n.122 ), .b(\n.63 ), .a(\g$129 ), .O(n145)); /* a comment */
  mix6 U_269 (.O(\g$289 ), .f(w_54), .d(\n.259 ), .e(\g$274 ), .b(w_286), .a(\g$280 ), .c(w_279));
  xor4 u306 (.b(\g$297 ), .c(w_299), .d(x12[1]), .a(w_317), .O(\g$326 ));  // a comment
  (* keep *) mux4 \inst$326  (.O(\n.346 ), .b(n345), .d(\n.340 ), .a(\g$333 ), .s0(w_343), .s1(w_292), .c(\n.328 ));
  and4 \inst$254  (.c(\g$272 ), .a(\g$262 ), .d(\n.260 ), .b(\g$254 ), .O(\g$274 ));
  or2 U_159 (.O(w_179), .b(\n.178 ), .a(\g$46 )); /* a comment */
  and4 \inst$426  (.a(n441), .b(\n.438 ), .d(w_203), .c(w_416), .O(\g$446 )); /* a comment */
  (* keep *) mix6 u341 (.c(n349), .d(\g$333 ), .b(\g$46 ), .e(n342), .a(w_343), .O(n361), .f(1'b0)); /* a comment */
  (* keep *) maj3 \inst$181  (.c(w_183),
      .b(\g$93 ), .O(\n.201 ), .a(\n.171 ));
  and3 u457 (.c(w_471), .a(n465), .b(\n.447 ), .O(w_477));  // a comment
  or4 U_420 (.d(n415),
      .O(n440), .a(\n.87 ), .b(w_421), .c(n422));
  xor2 U_103 (.O(n123), .b(\n.101 ), .a(w_121));
  aoi22 \inst$462  (.d(\g$398 ), .Y(n482), .c(n468), .a(w_453), .b(\g$458 ));
  (* keep *) or4 U_475 (.O(w_495), .c(w_470), .b(n469), .d(\g$269 ), .a(w_489));
  (* keep *) maj3 \inst$104  (.a(\n.106 ),
      .O(n124), .b(\n.75 ), .c(n123));
  (* keep *) ao22 u256 (.a(n250), .d(w_256), .b(\g$167 ), .c(\g$257 ), .O(\n.276 ));  // a comment
  mux4 U_116 (.c(\n.108 ), .d(\g$131 ), .s0(\g$116 ), .s1(w_113), .a(\g$115 ), .b(n123), .O(w_136));
  (* keep *) mux4 \inst$218  (.a(n219), .c(n237), .b(w_226), .s1(n208), .d(\g$223 ), .O(w_238), .s0(\n.234 )); /* a comment */
  (* keep *) and4 u282 (.d(w_292), .O(n302), .c(\g$297 ), .b(n95), .a(\g$280 )); /* a comment */
  (* keep *) orn2 U_20 (.b(t0[0]), .a(\n.23 ), .O(t0[2])); /* a comment */
  or3 \inst$485  (.b(\n.481 ), .O(n505), .a(n345), .c(w_492)); /* a comment */
  xor4 \inst$195  (.O(n215), .c(\n.102 ), .b(w_190), .a(\g$211 ), .d(w_189));
  assign n277 = 1'b1; /* a comment */
  xor2 U_205 (.O(n225), .b(w_203), .a(w_200));
  or3 U_371 (.a(w_36), .c(w_387), .O(w_391), .b(w_383));  // a comment
  aoi22 u37 (.c(\g$39 ),
      .b(\g$46 ), .d(t0[0]), .a(\g$52 ), .Y(\n.57 ));
  (* keep *) mix6 u64 (.c(\n.71 ), .f(\n.57 ), .b(n58), .e(w_76), .d(\g$83 ), .a(\g$62 ), .O(w_84)); /* a comment */
  assign e4[1] = n506;
  nor3 U_48 (.Y(\g$68 ), .a(n44), .c(\n.63 ), .b(\g$52 ));  // a comment
  (* keep *) and2 U_368 (.O(w_388), .b(\n.362 ), .a(w_387));
  and2 U_471 (.b(w_384), .a(\n.475 ), .O(w_491));  // a comment
  aoi22 U_474 (.c(\n.484 ),
      .a(w_483), .Y(n494), .d(n468), .b(w_334));
  buf u134 (.Y(\n.154 ), .a(\g$139 ));
  nor2 \inst$74  (.Z(w_94), .a(w_78), .b(\n.75 ));
  assign n95 = 1'b1;
  (* keep *) ao222 \inst$241  (.a(1'b0), .O(n261), .d(n237), .b(\n.234 ), .f(w_231), .e(\n.241 ), .c(w_256));  // a comment
  ao22 \inst$92  (.d(n88),
      .a(n82), .b(n97), .O(w_112), .c(\g$103 ));  // a comment
  nor2 u374 (.b(w_364),
      .Z(n394), .a(n372)); /* a comment */
  xnor2 \inst$234  (.b(n236),
      .a(\n.233 ), .O(\g$254 ));
  ao222 u70 (.c(\g$64 ),
      .d(\n.66 ), .e(\n.43 ), .f(n88), .b(\g$86 ), .a(w_81), .O(\g$90 )); /* a comment */
  xnor2 u19 (.b(x2), .a(n35), .O(\g$39 ));
  (* keep *) aoi22 U_169 (.c(w_59), .d(n95), .Y(w_189), .a(n160), .b(\g$174 ));
  (* keep *) xor2 \inst$444  (.a(n449),
      .b(n441), .O(w_464));  // a comment
  xnor2 \inst$477  (.b(\g$428 ), .O(\n.497 ), .a(\n.484 ));
  and3 U_105 (.c(\g$116 ), .b(w_98), .a(\n.122 ), .O(n125));
  assign \n.368  = 1'b0;
  or2 U_446 (.O(w_466), .b(\n.438 ), .a(\g$62 )); /* a comment */
  aoi22 \inst$23  (.b(x1[2]), .Y(\n.43 ), .a(x4), .c(x0), .d(\n.31 ));
  maj3 u334 (.c(w_334), .O(n354), .a(w_190), .b(n349));  // a comment
  aoi22 u298 (.a(n291), .c(\g$312 ), .d(n145), .b(1'b0), .Y(w_318)); /* a comment */
  (* keep *) orn2 U_4 (.b(x11), .O(\g$24 ), .a(\n.21 )); /* a comment */
  andn2 u276 (.b(\g$268 ), .a(\n.278 ), .O(\n.296 ));
  and2 \inst$126  (.b(1'b1), .O(w_146), .a(1'b1));  // a comment
  mux4 U_208 (.c(n217), .O(\n.228 ), .a(n208), .b(\g$212 ), .s0(\g$147 ), .s1(n210), .d(\g$199 )); /* a comment */
  inv \inst$233  (.O(\n.253 ), .a(\n.246 ));
  (* keep *) nor2 u355 (.b(\g$373 ), .Z(w_375), .a(w_348));
  muxb \inst$317  (.s(\n.308 ), .\d[0] (\n.307 ), .Z(\g$337 ), .\d[1] (\g$335 ));
  (* keep *) maj3 \inst$344  (.c(n350), .a(\n.351 ), .O(w_364), .b(\g$24 )); /* a comment */
  nor2 U_14 (.b(\n.28 ), .a(x4), .Z(t0[1]));
  (* keep *) or4 u227 (.c(n237),
      .O(\g$247 ), .b(\n.182 ), .a(\n.241 ), .d(w_230));
  ao22 U_454 (.O(\g$474 ), .b(n456), .a(w_466), .c(n449), .d(n468));
  (* keep *) oai21 u293 (.Y(\g$313 ), .c(n304), .a(w_292), .b(\g$191 ));
  maj3 U_196 (.c(1'b0), .b(\g$129 ), .a(\g$188 ), .O(w_216)); /* a comment */
  (* keep *) xor2 U_258 (.b(w_84),
      .a(w_271), .O(\n.278 ));
  xnor2 U_263 (.a(n273),
      .b(\n.253 ), .O(\g$283 ));
  xor2 \inst$273  (.O(w_293), .a(w_94), .b(w_287));
  and2 U_8 (.O(\n.28 ), .b(\x1[1] ), .a(x1[2]));
  oai22 U_442 (.d(\g$458 ), .Y(\g$462 ), .a(\g$457 ), .c(\n.438 ), .b(n454));
  ao222 U_84 (.f(\n.77 ),
      .d(w_76), .c(n96), .e(w_78), .a(\n.87 ), .b(\n.102 ), .O(\n.104 )); /* a comment */
  nand3 u204 (.Y(\n.224 ), .c(n195), .a(\n.202 ), .b(\n.201 ));
  (* keep *) buf U_393 (.a(w_412), .Y(\g$413 ));
  (* keep *) nand3 u27 (.c(n33), .Y(\g$47 ), .a(x1[1]), .b(\n.23 ));
  andn2 \inst$268  (.a(\g$247 ), .b(n277), .O(n288));
  or4 u87 (.c(w_100), .b(\g$93 ), .d(\n.102 ), .O(\g$107 ), .a(\g$68 ));
  xor3 U_54 (.O(\g$74 ), .b(\n.28 ), .a(t1), .c(\n.57 ));
  and4 U_345 (.c(n345), .d(\n.341 ), .a(\g$359 ), .b(\n.28 ), .O(\g$365 )); /* a comment */
  xor4 U_130 (.c(\g$128 ), .b(\n.138 ), .a(\n.122 ), .d(\g$139 ), .O(\n.150 )); /* a comment */
  nor2 \inst$223  (.Z(n243), .a(n215), .b(w_214));
  (* keep *) and4 U_174 (.b(\g$174 ), .d(\g$184 ), .c(x12[0]), .a(\g$170 ), .O(w_194));
  xor4 U_243 (.c(\n.233 ), .O(w_263), .d(\g$248 ), .b(n242), .a(\g$257 ));
  ao22 u403 (.d(\g$417 ),
      .b(n409), .a(n225), .c(n407), .O(w_423));
  (* keep *) ao22 U_6 (.d(x9),
      .b(\g$24 ), .c(x11), .O(n26), .a(\n.21 ));  // a comment
  (* keep *) oai22 u228 (.c(\n.246 ), .b(\n.75 ), .Y(\g$248 ), .a(\n.234 ), .d(\g$223 ));
  muxb U_110 (.s(\g$52 ), .Z(\n.130 ), .\d[0] (\n.101 ), .\d[1] (n105));
  (* keep *) xor2 u331 (.O(\n.351 ), .b(1'b1), .a(\g$326 )); /* a comment */
  xnor2 U_499 (.b(w_508), .O(e4[2]), .a(\n.490 ));
  or3 u397 (.b(w_399), .c(n409), .O(\g$417 ), .a(n405));
  xor4 \inst$165  (.O(w_185), .d(n169), .a(\n.75 ), .b(\n.163 ), .c(\n.178 ));
  maj3 U_28 (.O(w_48), .b(n33), .c(\g$38 ), .a(n35));
  mix6 \inst$372  (.b(\g$295 ), .O(w_392), .a(w_364), .f(\n.362 ), .d(\g$365 ), .c(1'b1), .e(\n.253 ));  // a comment
  or3 U_338 (.c(\n.329 ), .O(n358), .b(n332), .a(n354));
  and3 U_107 (.O(\g$127 ), .c(w_113), .b(\n.122 ), .a(\g$103 ));
  and4 u201 (.O(n221), .d(n42), .b(n219), .a(\g$49 ), .c(w_216));
  (* keep *) andn2 \inst$32  (.a(n41), .O(\g$52 ), .b(\n.28 ));  // a comment
  ao22 U_382 (.O(\n.402 ), .b(\g$373 ), .c(\n.382 ), .a(\g$269 ), .d(\g$398 ));
  muxb \inst$262  (.\d[1] (\g$274 ), .Z(\n.282 ), .s(\n.253 ), .\d[0] (w_279));
  (* keep *) or4 u160 (.d(1'b1), .O(w_180), .a(w_172), .b(n169), .c(\n.177 ));  // a comment
  mux4 u443 (.s0(\g$458 ), .b(w_439), .d(\g$451 ), .a(w_81), .c(\n.445 ), .s1(\n.447 ), .O(w_463));
  xor2 U_357 (.b(\g$355 ), .O(n377), .a(\g$373 )); /* a comment */
  aoi21 U_113 (.Y(\n.133 ), .a(w_118), .c(w_126), .b(w_112));
  (* keep *) mix6 \inst$272  (.c(\n.282 ), .e(\g$275 ), .a(w_279), .f(\n.276 ), .O(w_292), .b(n277), .d(n273)); /* a comment */
endmodule
