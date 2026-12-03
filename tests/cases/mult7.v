// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
(* top = 1 *)
module miter (x0, x1, x2, x3, x4, x5, x6, e0);
  wire n23;  // a comment
  wire w_167;
  wire n37;
  wire n403;
  wire w_199; /* a comment */
  wire w_367;
  wire t1;
  wire w_335;
  wire w_133;
  wire w_270;  // a comment
  wire n81;  // a comment
  wire w_416;  // a comment
  wire w_339; /* a comment */
  wire w_373;
  wire w_115;
  wire n57;
  wire n328;
  output [1:15] e0;
  wire w_152; /* a comment */
  wire n299;  // a comment
  wire n321;
  wire n253;
  wire w_278;  // a comment
  wire w_265;
  wire n50; /* a comment */
  wire n431;  // a comment
  wire w_142;
  wire n332;  // a comment
  wire n309; /* a comment */
  wire signed [6:5] t3;
  wire n89;  // a comment
  wire n349;
  wire w_27;
  wire w_346; /* a comment */
  wire w_255;
  input wire x2, x3, x4;
  wire w_67;  // a comment
  wire n156;
  wire w_114;
  wire w_53;  // a comment
  wire w_401;  // a comment
  wire [1:4] t0;
  wire w_284;
  wire n320;
  wire w_66;
  wire n150;  // a comment
  wire n236;
  wire n64;
  wire w_360;
  wire w_139;
  wire w_209;  // a comment
  wire n95; /* a comment */
  wire w_197;
  wire w_354;
  wire n229;
  wire w_137;
  wire w_73; /* a comment */
  wire w_315; /* a comment */
  input x0, x1;
  wire [2:1] t2;  // a comment
  wire n43;
  wire n189; /* a comment */
  wire n207;
  wire n183;  // a comment
  wire n293;
  wire n180;
  wire w_225; /* a comment */
  wire w_26;
  wire n104; /* a comment */
  wire n124;  // a comment
  wire n93;
  wire w_74;
  wire n327;
  wire w_159;
  input signed [0:1] x5;
  wire w_314;
  wire w_276;
  wire n356;
  wire n99;
  input wire signed [1:7] x6;
  wire w_71;  // a comment
  wire n323;
  wire n120;  // a comment
  wire w_164;
  wire n155;  // a comment
  wire n174;
  wire w_131;
  wire n415;
  wire n72;
  wire w_98;
  wire w_382;
  wire w_306;
  xor3 \inst$175  (.c(\n.188 ),
      .a(\g$157 ), .O(n189), .b(\g$166 ));
  and2 \inst$36  (.b(x6[1]),
      .a(x6[2]), .O(n50));
  maj3 \inst$162  (.a(n143), .b(\n.170 ), .O(\g$176 ), .c(n174));
  maj3 u27 (.b(w_26), .O(w_41), .a(t3[5]), .c(\t0[4] ));
  maj3 u214 (.c(n226),
      .O(\g$228 ), .b(1'b0), .a(n206));
  maj3 u102 (.O(\g$116 ), .a(\g$87 ), .b(1'b0), .c(w_114)); /* a comment */
  xor3 \inst$115  (.b(\g$107 ), .O(\g$129 ), .c(n128), .a(\n.100 ));  // a comment
  (* keep *) xor2 u67 (.b(1'b0), .a(w_55), .O(n81));  // a comment
  maj3 u416 (.b(n402), .a(n195), .c(\n.428 ), .O(\n.430 ));
  maj3 \inst$398  (.O(\g$412 ), .b(n393), .c(\g$410 ), .a(w_177));  // a comment
  (* keep *) xor3 u278 (.c(\g$291 ), .O(n292), .b(w_270), .a(w_265));  // a comment
  and2 \inst$210  (.b(1'b0), .O(\n.224 ), .a(w_202));
  maj3 U_112 (.O(\n.126 ), .b(\g$105 ), .c(n124), .a(\n.97 ));
  assign e0[11] = \n.413 ;
  maj3 u328 (.O(\n.342 ), .c(\g$340 ), .a(n309), .b(n332));
  xor3 u309 (.c(w_322), .b(n299), .O(n323), .a(n293));  // a comment
  inv u380 (.O(\g$394 ),
      .a(w_369));  // a comment
  and2 U_90 (.b(x6[3]),
      .a(x6[2]), .O(n104)); /* a comment */
  and2 \inst$228  (.a(x0), .O(\g$242 ), .b(x6[4]));
  maj3 u80 (.O(n94), .b(\g$76 ), .c(n92), .a(w_67));  // a comment
  (* keep *) xor3 U_192 (.a(1'b0), .O(n206), .b(1'b0), .c(\n.205 ));
  (* keep *) and2 U_230 (.b(x6[4]), .a(\x6[5] ), .O(n244));
  maj3 u296 (.O(w_310), .c(\n.308 ), .a(w_280), .b(1'b0));
  and2 U_206 (.b(x6[1]), .O(w_220), .a(x4));
  xor3 u339 (.a(n321), .O(n353), .b(w_329), .c(\g$352 ));  // a comment
  and2 \inst$126  (.b(n138), .O(\n.140 ), .a(\g$109 ));
  xor3 u337 (.b(n328),
      .O(\g$351 ), .a(n319), .c(\g$350 ));
  maj3 U_146 (.a(\g$129 ), .b(\g$136 ), .c(\n.158 ), .O(\n.160 ));
  and2 u63 (.a(x0),
      .O(\g$77 ), .b(x6[4])); /* a comment */
  xor3 U_360 (.O(n374),
      .b(n371), .c(w_373), .a(\g$345 ));
  maj3 U_367 (.O(w_381), .c(\n.379 ), .a(\g$351 ), .b(n371));
  and2 \inst$96  (.b(1'b0),
      .a(n81), .O(\n.110 ));
  xor3 U_55 (.O(\g$69 ), .a(\g$45 ), .c(n68), .b(\n.52 ));
  and2 u62 (.b(x6[4]),
      .O(\g$76 ), .a(\x6[2] ));
  (* keep *) xor3 \inst$97  (.b(1'b0), .c(\n.110 ), .a(w_83), .O(w_111));
  maj3 \inst$50  (.O(n64), .a(n38), .c(\n.62 ), .b(\g$49 ));
  xor3 \inst$240  (.O(\g$254 ),
      .c(n253), .b(1'b0), .a(\g$231 ));
  (* keep *) xor3 \inst$145  (.c(\n.158 ), .b(\g$136 ), .a(\g$129 ), .O(w_159));
  (* keep *) xor3 U_24 (.a(w_18), .O(n38), .c(n37), .b(t1));
  xor3 U_129 (.O(n143), .b(n138), .c(w_142), .a(\g$113 )); /* a comment */
  xor3 U_399 (.O(\n.413 ), .c(\g$412 ), .a(n179), .b(\g$394 ));
  maj3 \inst$392  (.a(n171), .c(1'b1), .O(n406), .b(\n.390 ));  // a comment
  and2 U_259 (.a(w_246), .O(\n.273 ), .b(1'b0));
  (* keep *) maj3 \inst$332  (.b(\n.325 ), .O(w_346), .a(\g$313 ), .c(n344));
  xor3 U_417 (.c(\n.430 ), .O(n431), .b(n403), .a(w_196)); /* a comment */
  (* keep *) xor3 u57 (.b(w_53), .O(w_71), .c(\n.70 ), .a(\n.46 ));
  maj3 U_304 (.c(n316), .O(\n.318 ), .b(\g$296 ), .a(w_288));
  maj3 U_292 (.O(w_306), .c(\g$304 ), .a(w_276), .b(1'b0)); /* a comment */
  xor3 u169 (.O(n183), .c(w_182), .a(\g$151 ), .b(\g$163 ));
  maj3 \inst$342  (.O(n356), .c(w_354), .b(\n.330 ), .a(n323));
  and2 \inst$68  (.b(1'b0), .a(w_55), .O(\n.82 )); /* a comment */
  and2 U_314 (.O(n328), .b(x5[1]), .a(x6[2])); /* a comment */
  and2 \inst$8  (.b(x1), .a(x5[0]), .O(\g$22 )); /* a comment */
  and2 \inst$285  (.b(x6[6]), .a(x6[5]), .O(n299));
  maj3 U_197 (.O(\g$211 ), .b(1'b0), .c(w_209), .a(1'b0));
  (* keep *) xor3 u368 (.O(w_382), .c(w_381), .a(n353), .b(n371));  // a comment
  (* keep *) maj3 \inst$54  (.a(\n.42 ), .O(n68), .b(\g$51 ), .c(w_66));
  xor3 U_266 (.c(n279), .O(w_280), .a(\g$254 ), .b(1'b0)); /* a comment */
  maj3 u365 (.c(\n.377 ), .a(n349), .b(n371), .O(\n.379 ));
  (* keep *) maj3 U_148 (.b(w_137), .O(\g$162 ), .a(\g$130 ), .c(\n.160 ));
  xor2 U_319 (.b(n332),
      .O(\n.333 ), .a(n301));
  (* keep *) maj3 \inst$58  (.b(w_53), .a(\n.46 ), .c(\n.70 ), .O(n72)); /* a comment */
  maj3 U_263 (.a(w_250), .b(1'b0), .O(\n.277 ), .c(\g$275 ));  // a comment
  and2 U_3 (.a(\x6[2] ), .b(x6[7]), .O(t3[6]));
  and2 \inst$288  (.b(1'b0), .a(\n.272 ), .O(\g$302 ));
  xor3 \inst$351  (.c(\g$364 ), .O(\n.365 ), .b(n359), .a(\g$337 )); /* a comment */
  xor2 u209 (.b(1'b0), .a(w_202), .O(\g$223 ));
  (* keep *) and2 \inst$17  (.a(\n.14 ),
      .O(\g$31 ), .b(1'b0));
  (* keep *) xor3 U_198 (.O(\g$212 ), .b(1'b0), .a(1'b0), .c(\g$211 ));
  maj3 u302 (.b(\g$295 ), .a(\n.286 ), .O(n316), .c(w_314));  // a comment
  maj3 U_116 (.c(n128), .b(\g$107 ), .O(\g$130 ), .a(\n.100 ));
  and2 u42 (.a(w_30), .O(\n.56 ), .b(n54));
  assign n371 = 1'b0;
  and2 \inst$38  (.O(\n.52 ), .b(x6[1]), .a(x4));
  (* keep *) maj3 U_340 (.b(w_329), .a(n321), .c(\g$352 ), .O(w_354));  // a comment
  (* keep *) and2 u0 (.O(\n.14 ),
      .a(x5[0]), .b(\x6[7] ));  // a comment
  and2 u12 (.a(x0), .b(x1), .O(w_26));
  xor2 U_347 (.a(\n.333 ), .b(n359), .O(\n.361 ));
  xor3 U_411 (.a(\g$191 ), .b(w_400), .O(e0[5]), .c(\g$424 ));  // a comment
  maj3 \inst$371  (.b(n371), .c(\g$383 ), .O(n385), .a(\g$355 ));
  maj3 u224 (.O(\n.238 ), .b(w_220), .a(\n.217 ), .c(n236));  // a comment
  and2 u1 (.b(x6[7]), .a(x3), .O(n15));  // a comment
  maj3 \inst$160  (.O(n174),
      .a(n141), .c(\n.172 ), .b(\n.170 )); /* a comment */
  maj3 \inst$324  (.O(w_338), .c(\n.336 ), .b(n332), .a(n305));  // a comment
  and2 U_10 (.b(x1), .a(x2), .O(t2[1])); /* a comment */
  xor3 \inst$244  (.c(\g$257 ), .a(w_235), .O(\g$258 ), .b(\n.241 )); /* a comment */
  maj3 U_269 (.a(\n.256 ), .b(1'b0), .O(\g$283 ), .c(\n.281 ));
  (* keep *) xor3 \inst$99  (.c(\n.112 ), .b(1'b0), .O(\g$113 ), .a(\n.85 ));
  and2 \inst$89  (.O(w_103),
      .b(\x6[3] ), .a(x2));
  (* keep *) maj3 \inst$76  (.a(\n.63 ), .O(\g$90 ), .c(\g$88 ), .b(w_74));
  maj3 \inst$138  (.O(w_152), .c(n150), .a(\g$121 ), .b(\g$132 ));
  (* keep *) xor3 U_53 (.O(w_67), .b(\g$51 ), .c(w_66), .a(\n.42 )); /* a comment */
  and2 u311 (.a(x5[0]), .b(\x5[1] ), .O(\n.325 ));
  (* keep *) xor3 U_264 (.O(w_278), .c(\n.277 ), .b(1'b0), .a(\g$252 ));
  maj3 \inst$23  (.O(n37), .a(t3[6]), .c(\t0[3] ), .b(t2[1]));  // a comment
  (* keep *) and2 u65 (.b(x6[4]), .a(x6[5]), .O(\n.79 ));
  maj3 U_176 (.c(\n.188 ), .b(\g$166 ), .a(\g$157 ), .O(\n.190 )); /* a comment */
  (* keep *) maj3 U_142 (.a(n125), .b(w_134), .O(n156), .c(\n.154 ));  // a comment
  maj3 u172 (.c(w_184), .b(w_164), .O(\n.186 ), .a(\g$153 ));
  xor3 u370 (.a(\g$355 ), .b(n371), .O(w_384), .c(\g$383 )); /* a comment */
  maj3 u279 (.b(w_270), .O(n293), .c(\g$291 ), .a(w_265));
  maj3 u82 (.a(\g$69 ), .b(\g$77 ), .O(\n.96 ), .c(n94));
  xor3 U_238 (.a(n229), .O(\g$252 ), .c(\g$251 ), .b(1'b0)); /* a comment */
  xor3 U_393 (.O(n407), .a(\g$173 ), .c(n406), .b(\n.391 )); /* a comment */
  and2 u253 (.O(\n.267 ), .b(x6[3]), .a(x6[2]));
  maj3 U_273 (.a(w_260), .O(w_287), .b(\n.267 ), .c(\n.285 )); /* a comment */
  maj3 U_414 (.c(\g$426 ), .b(w_401), .O(\n.428 ), .a(n193));
  xor3 u196 (.b(1'b0), .a(1'b0), .c(w_209), .O(\g$210 ));
  maj3 u418 (.a(w_196), .O(w_432), .c(\n.430 ), .b(n403));
  and2 U_320 (.O(\g$334 ), .b(n332), .a(n301));
  (* keep *) maj3 U_56 (.b(\n.52 ), .O(\n.70 ), .c(n68), .a(\g$45 ));
  (* keep *) xor3 u305 (.c(\n.318 ), .O(n319), .b(\n.297 ), .a(\n.290 ));
  maj3 \inst$128  (.c(\n.140 ), .b(n138), .a(w_111), .O(w_142));
  maj3 \inst$222  (.a(\n.214 ), .b(n219), .O(n236), .c(\n.234 ));
  and2 U_88 (.b(x6[3]), .a(x3), .O(\n.102 ));
  (* keep *) xor3 \inst$274  (.a(\n.262 ), .c(w_287), .O(w_288), .b(w_268));  // a comment
  maj3 U_239 (.b(1'b0), .O(n253), .a(n229), .c(\g$251 ));
  maj3 \inst$98  (.a(w_83), .O(\n.112 ), .c(\n.110 ), .b(1'b0));
  (* keep *) xor3 u366 (.c(\n.379 ),
      .O(\g$380 ), .a(\g$351 ), .b(n371));
  (* keep *) tie1 u346 (.O(w_360));
  (* keep *) xor3 U_405 (.a(\n.185 ), .c(\g$418 ), .O(w_419), .b(\n.397 ));
  maj3 \inst$275  (.c(w_287),
      .O(\n.289 ), .a(\n.262 ), .b(w_268));  // a comment
  inv u384 (.O(\g$398 ), .a(\g$378 ));
  (* keep *) and2 U_5 (.O(\t3[5] ), .a(x4), .b(x6[7]));
  (* keep *) xor3 \inst$131  (.c(\n.144 ), .b(n138), .O(\g$145 ), .a(w_115));
  xor3 U_323 (.b(n332), .O(\g$337 ), .a(n305), .c(\n.336 ));
  xor3 U_413 (.c(\g$426 ),
      .O(e0[4]), .b(w_401), .a(n193));
  (* keep *) xor3 u355 (.a(\n.341 ), .O(w_369), .c(\g$368 ), .b(w_360)); /* a comment */
  and2 \inst$284  (.b(x6[6]), .O(w_298), .a(x4));
  maj3 u298 (.b(1'b0), .a(\n.282 ), .c(w_310), .O(\n.312 )); /* a comment */
  maj3 \inst$310  (.b(n299), .O(n324), .a(n293), .c(w_322));
  (* keep *) and2 \inst$33  (.O(\g$47 ), .b(x6[1]), .a(x5[0]));
  xor3 \inst$415  (.a(n195), .b(n402), .c(\n.428 ), .O(\n.429 ));
  xor3 \inst$165  (.a(\g$147 ),
      .b(\n.170 ), .O(n179), .c(n178));  // a comment
  (* keep *) xor3 U_297 (.O(w_311), .c(w_310), .a(\n.282 ), .b(1'b0));  // a comment
  xor3 U_291 (.O(n305),
      .b(1'b0), .c(\g$304 ), .a(w_276));
  maj3 u104 (.a(n89), .b(\g$101 ), .c(\g$116 ), .O(\g$118 ));  // a comment
  maj3 U_72 (.c(\g$84 ), .a(\n.59 ), .b(1'b0), .O(w_86));
  xor3 u395 (.b(\g$392 ), .a(\n.175 ), .c(\n.408 ), .O(e0[13]));  // a comment
  xor3 \inst$221  (.O(w_235), .b(n219), .a(\n.214 ), .c(\n.234 ));
  (* keep *) maj3 \inst$164  (.c(\g$176 ),
      .O(n178), .a(\g$145 ), .b(\n.170 ));
  maj3 \inst$130  (.c(w_142), .O(\n.144 ), .a(\g$113 ), .b(n138));  // a comment
  maj3 U_265 (.a(\g$252 ), .b(1'b0), .O(n279), .c(\n.277 ));
  (* keep *) maj3 u70 (.b(1'b0), .O(\g$84 ), .c(\n.82 ), .a(n57));
  and2 \inst$155  (.O(\g$169 ),
      .a(x6[5]), .b(x5[1])); /* a comment */
  maj3 U_408 (.a(\g$187 ), .b(\g$398 ), .c(\g$420 ), .O(\n.422 ));
  xor3 \inst$133  (.O(\g$147 ), .c(\n.146 ), .a(\n.117 ), .b(n138)); /* a comment */
  and2 u35 (.b(\x6[1] ), .a(x2), .O(\g$49 ));
  assign e0[14] = n407; /* a comment */
  and2 U_152 (.a(x6[2]), .O(\g$166 ), .b(x5[1]));
  xor3 U_215 (.O(n229), .c(\g$228 ), .a(n208), .b(1'b0));
  and2 U_121 (.a(x0), .b(x6[6]), .O(\g$135 ));
  (* keep *) maj3 U_46 (.a(t0[2]),
      .c(\g$58 ), .b(\g$47 ), .O(\n.60 ));
  (* keep *) xor3 U_295 (.a(w_280), .O(n309), .b(1'b0), .c(\n.308 ));
  maj3 U_361 (.O(w_375), .b(n371), .c(w_373), .a(\g$345 ));
  maj3 \inst$218  (.a(\g$210 ), .O(\n.232 ), .c(w_230), .b(1'b0));
  tie0 \inst$156  (.O(\n.170 ));  // a comment
  (* keep *) xor3 u333 (.a(w_315), .O(\g$347 ), .b(n326), .c(w_346));  // a comment
  (* keep *) maj3 \inst$404  (.a(n183), .c(w_416), .b(\g$396 ), .O(\g$418 ));
  xor3 u353 (.O(w_367), .b(n359), .a(w_339), .c(\g$366 ));  // a comment
  xor3 U_69 (.O(w_83), .c(\n.82 ), .a(n57), .b(1'b0));
  (* keep *) xor3 U_248 (.c(n261), .a(\g$239 ), .b(\n.243 ), .O(\n.262 ));
  xor3 \inst$307  (.a(n292), .b(w_298), .c(n320), .O(n321));  // a comment
  xor3 \inst$79  (.a(w_67), .c(n92), .O(n93), .b(\g$76 ));
  xor2 U_125 (.b(n138),
      .a(\g$109 ), .O(w_139));
  (* keep *) and2 U_150 (.b(x5[1]), .a(x3), .O(w_164));
  maj3 \inst$322  (.O(\n.336 ), .c(\g$334 ), .b(n332), .a(\n.303 ));
  maj3 u170 (.b(\g$163 ),
      .O(w_184), .a(\g$151 ), .c(w_182));  // a comment
  maj3 U_110 (.O(n124),
      .b(n104), .c(\g$122 ), .a(n95));
  xor3 \inst$161  (.c(n174),
      .a(n143), .b(\n.170 ), .O(\n.175 ));  // a comment
  xor3 u137 (.c(n150), .b(\g$132 ), .O(\g$151 ), .a(\g$121 )); /* a comment */
  (* keep *) xor3 \inst$77  (.b(\g$75 ), .a(\g$65 ), .c(\g$90 ), .O(n91));
  and2 U_39 (.b(x6[1]), .a(x6[5]), .O(w_53)); /* a comment */
  maj3 U_363 (.O(\n.377 ), .c(w_375), .a(\g$347 ), .b(n371));
  and2 U_255 (.a(x4), .O(\g$269 ), .b(x6[3]));
  (* keep *) xor3 u47 (.b(w_48), .c(\n.60 ), .a(w_36), .O(\n.61 ));
  assign e0[2] = n431; /* a comment */
  maj3 u373 (.a(\g$357 ), .c(n385), .O(n387), .b(n371));
  xor2 U_157 (.a(w_139), .b(\n.170 ), .O(n171)); /* a comment */
  maj3 U_375 (.a(\g$358 ), .O(\n.389 ), .b(n371), .c(n387));
  maj3 U_277 (.a(w_264), .O(\g$291 ), .c(\n.289 ), .b(\g$269 ));
  xor3 U_217 (.O(\g$231 ), .a(\g$210 ), .c(w_230), .b(1'b0));
  (* keep *) and2 U_149 (.O(\g$163 ), .a(x5[0]), .b(x5[1]));
  and2 \inst$34  (.O(w_48), .a(x3), .b(x6[1]));
  (* keep *) maj3 u108 (.c(n120), .O(\g$122 ), .b(w_103), .a(n93));  // a comment
  xor3 \inst$113  (.a(n99), .b(\g$106 ), .O(n127), .c(\n.126 ));  // a comment
  xor3 u26 (.a(t3[5]), .O(\n.40 ), .b(w_26), .c(t0[4]));
  xor3 u171 (.c(w_184),
      .O(\n.185 ), .b(w_164), .a(\g$153 ));
  (* keep *) xor3 u181 (.b(\g$169 ), .O(n195), .c(\n.194 ), .a(\g$162 ));
  maj3 u247 (.O(n261), .a(\g$237 ), .c(\g$259 ), .b(\g$242 ));  // a comment
  and2 U_119 (.b(x6[6]), .a(x2), .O(w_133)); /* a comment */
  xor3 U_246 (.O(w_260), .b(\g$242 ), .a(\g$237 ), .c(\g$259 ));
  inv u376 (.a(\n.361 ), .O(\n.390 ));
  (* keep *) and2 \inst$14  (.O(\t0[1] ), .a(x6[5]), .b(x1));  // a comment
  and2 \inst$315  (.O(w_329), .b(x5[1]), .a(x0));
  maj3 \inst$201  (.c(\g$213 ), .a(w_197), .O(\g$215 ), .b(w_199));
  maj3 u216 (.b(1'b0), .O(w_230), .a(n208), .c(\g$228 ));
  (* keep *) xor3 U_105 (.b(\n.102 ), .O(\n.119 ), .c(\g$118 ), .a(n91));
  inv u419 (.a(w_432), .O(e0[1])); /* a comment */
  maj3 \inst$241  (.c(n253), .a(\g$231 ), .b(1'b0), .O(w_255));
  maj3 U_412 (.c(\g$424 ), .b(w_400), .a(\g$191 ), .O(\g$426 ));
  (* keep *) xor3 u325 (.b(n332),
      .a(\g$307 ), .O(w_339), .c(w_338));
  maj3 U_354 (.a(w_339), .b(n359), .c(\g$366 ), .O(\g$368 )); /* a comment */
  and2 \inst$154  (.b(\x5[1] ),
      .O(\g$168 ), .a(x4));
  maj3 U_352 (.b(n359), .O(\g$366 ), .c(\g$364 ), .a(\g$337 )); /* a comment */
  xor3 \inst$349  (.b(n359), .a(w_335), .c(\g$362 ), .O(\g$363 ));
  xor3 \inst$163  (.a(\g$145 ), .O(w_177), .b(\n.170 ), .c(\g$176 ));  // a comment
  (* keep *) inv u377 (.O(\n.391 ),
      .a(\g$363 ));  // a comment
  and2 u4 (.O(w_18), .b(x6[7]), .a(x0));
  (* keep *) xor3 u173 (.b(n165), .O(\g$187 ), .c(\n.186 ), .a(n155));  // a comment
  and2 \inst$205  (.O(n219), .a(x0), .b(\x6[1] )); /* a comment */
  maj3 \inst$344  (.c(n356), .b(\g$331 ), .O(\g$358 ), .a(n324)); /* a comment */
  (* keep *) xor3 u303 (.O(\n.317 ), .a(w_288), .c(n316), .b(\g$296 ));  // a comment
  xor2 U_16 (.b(1'b0),
      .a(\n.14 ), .O(w_30));
  (* keep *) maj3 u326 (.O(\g$340 ), .b(n332), .c(w_338), .a(\g$307 ));
  xor3 U_409 (.a(n189),
      .c(\n.422 ), .O(e0[6]), .b(w_399));
  (* keep *) maj3 u308 (.a(n292), .c(n320), .b(w_298), .O(w_322));
  maj3 U_166 (.O(n180), .b(\n.170 ), .c(n178), .a(\g$147 )); /* a comment */
  xor3 u260 (.c(\n.273 ), .a(\g$248 ), .O(w_274), .b(1'b0));  // a comment
  xor3 \inst$159  (.c(\n.172 ), .a(n141), .O(\g$173 ), .b(\n.170 ));
  maj3 U_180 (.O(\n.194 ), .c(\n.192 ), .a(w_161), .b(\g$168 ));
  maj3 u306 (.c(\n.318 ), .b(\n.297 ), .a(\n.290 ), .O(n320)); /* a comment */
  maj3 \inst$84  (.a(w_71), .O(w_98), .c(\n.96 ), .b(w_78));
  xor3 u194 (.c(n207), .O(n208), .b(1'b0), .a(1'b0)); /* a comment */
  (* keep *) maj3 U_193 (.a(1'b0),
      .O(n207), .b(1'b0), .c(\n.205 ));
  xor3 u20 (.a(\g$16 ),
      .O(t0[2]), .c(\g$33 ), .b(n23));
  and2 U_64 (.O(w_78), .b(x6[4]), .a(x4));
  and2 \inst$123  (.a(\x6[5] ), .O(w_137), .b(x6[6]));
  (* keep *) maj3 \inst$106  (.O(n120),
      .c(\g$118 ), .a(n91), .b(\n.102 ));  // a comment
  (* keep *) xor2 \inst$188  (.a(1'b0), .O(w_202), .b(1'b0));
  xor3 u335 (.O(n349), .a(\n.317 ), .b(n327), .c(\g$348 ));  // a comment
  xor2 u232 (.O(w_246),
      .b(1'b0), .a(\g$223 ));
  (* keep *) xor3 u103 (.c(\g$116 ), .O(\n.117 ), .b(\g$101 ), .a(n89));
  xor3 U_147 (.a(\g$130 ), .b(w_137), .O(w_161), .c(\n.160 ));  // a comment
  xor3 u71 (.b(1'b0), .O(\n.85 ), .c(\g$84 ), .a(\n.59 ));  // a comment
  inv u385 (.O(w_399), .a(\g$380 ));
  (* keep *) maj3 U_245 (.O(\g$259 ), .b(\n.241 ), .a(w_235), .c(\g$257 ));
  inv U_383 (.O(\n.397 ), .a(w_376));  // a comment
  tie0 U_318 (.O(n332));
  (* keep *) xor3 u73 (.b(w_73), .O(\g$87 ), .c(w_86), .a(\n.61 ));
  xor3 \inst$135  (.O(\n.149 ), .c(\n.148 ), .b(w_131), .a(\n.119 ));
  maj3 U_336 (.c(\g$348 ), .O(\g$350 ), .a(\n.317 ), .b(n327));
  xor3 \inst$331  (.c(n344), .a(\g$313 ), .O(\g$345 ), .b(\n.325 ));
  xor3 \inst$107  (.b(w_103), .O(\g$121 ), .a(n93), .c(n120));  // a comment
  xor3 u407 (.a(\g$187 ), .O(e0[7]), .c(\g$420 ), .b(\g$398 )); /* a comment */
  (* keep *) maj3 U_191 (.b(1'b0), .c(\n.203 ), .O(\n.205 ), .a(1'b0)); /* a comment */
  maj3 \inst$52  (.a(\n.40 ), .O(w_66), .b(n50), .c(n64));  // a comment
  maj3 \inst$267  (.c(n279), .a(\g$254 ), .O(\n.281 ), .b(1'b0));
  xor3 U_49 (.a(n38),
      .b(\g$49 ), .O(\n.63 ), .c(\n.62 ));
  and2 u6 (.a(x6[5]), .b(x6[7]), .O(t2[2])); /* a comment */
  xor3 U_18 (.a(n15), .O(\n.32 ), .b(\g$22 ), .c(\g$31 ));
  assign e0[8:10] = {w_419, n417, n415};  // a comment
  maj3 \inst$25  (.c(n37), .O(\t0[4] ), .b(t1), .a(w_18)); /* a comment */
  maj3 \inst$48  (.b(w_48), .c(\n.60 ), .O(\n.62 ), .a(w_36));  // a comment
  (* keep *) and2 U_252 (.b(x6[3]), .O(w_266), .a(x2));  // a comment
  xor3 U_250 (.c(\n.263 ), .b(n244), .O(w_264), .a(\g$240 ));  // a comment
  xor3 \inst$75  (.a(\n.63 ),
      .b(w_74), .O(n89), .c(\g$88 ));
  xor3 u31 (.c(n43), .O(\g$45 ), .a(1'b0), .b(t0[1]));
  maj3 \inst$44  (.a(\n.32 ), .c(\n.56 ), .O(\g$58 ), .b(n54)); /* a comment */
  xor3 U_179 (.c(\n.192 ), .O(n193), .b(\g$168 ), .a(w_161));
  inv u379 (.a(w_367), .O(n393));  // a comment
  xor3 u327 (.a(n309), .b(n332), .c(\g$340 ), .O(\n.341 ));  // a comment
  (* keep *) and2 U_317 (.a(x6[5]),
      .b(x5[1]), .O(\g$331 ));
  maj3 u400 (.c(\g$412 ), .O(\n.414 ), .a(n179), .b(\g$394 ));  // a comment
  maj3 \inst$402  (.c(\n.414 ), .O(w_416), .a(n181), .b(\g$395 )); /* a comment */
  maj3 U_237 (.O(\g$251 ),
      .b(1'b0), .a(\n.227 ), .c(w_249));
  xor3 u211 (.b(1'b0), .O(w_225), .a(n204), .c(\n.224 ));
  (* keep *) maj3 U_114 (.O(n128),
      .b(\g$106 ), .a(n99), .c(\n.126 ));
  xor3 u83 (.c(\n.96 ), .a(w_71), .O(\n.97 ), .b(w_78)); /* a comment */
  (* keep *) maj3 u132 (.O(\n.146 ), .a(w_115), .c(\n.144 ), .b(n138));  // a comment
  maj3 u195 (.b(1'b0), .a(1'b0), .O(w_209), .c(n207));
  maj3 U_338 (.c(\g$350 ), .b(n328), .a(n319), .O(\g$352 ));
  xor2 U_41 (.b(n54),
      .a(w_30), .O(w_55));  // a comment
  xor3 \inst$397  (.a(w_177), .c(\g$410 ), .O(\e0[12] ), .b(n393)); /* a comment */
  maj3 U_19 (.a(n15), .b(\g$22 ), .O(\g$33 ), .c(\g$31 ));
  (* keep *) and2 u185 (.a(x4), .b(x1), .O(w_199));
  maj3 \inst$261  (.c(\n.273 ), .a(\g$248 ), .O(\g$275 ), .b(1'b0));  // a comment
  maj3 U_226 (.a(\n.218 ), .O(\g$240 ), .b(\n.221 ), .c(\n.238 ));  // a comment
  xor3 U_403 (.b(\g$396 ), .c(w_416), .a(n183), .O(n417)); /* a comment */
  maj3 U_74 (.O(\g$88 ), .c(w_86), .a(\n.61 ), .b(w_73));
  and2 \inst$91  (.O(\g$105 ), .b(x6[3]), .a(x0));
  (* keep *) and2 u158 (.a(w_139),
      .O(\n.172 ), .b(\n.170 ));
  (* keep *) maj3 U_300 (.c(\n.312 ), .O(w_314), .a(w_284), .b(n294));
  xor3 \inst$358  (.c(w_370), .O(\g$372 ), .b(n371), .a(\n.343 ));
  (* keep *) maj3 U_334 (.O(\g$348 ), .c(w_346), .a(w_315), .b(n326));
  maj3 \inst$369  (.c(w_381), .b(n371), .a(n353), .O(\g$383 ));
  tie0 u124 (.O(n138));
  and2 U_254 (.b(x6[3]), .a(x0), .O(w_268));
  (* keep *) xor3 u109 (.c(\g$122 ), .O(n123), .a(n95), .b(n104));  // a comment
  and2 u283 (.a(x0), .b(x6[6]), .O(\n.297 ));
  and2 u61 (.O(\g$75 ),
      .b(x6[4]), .a(x2));  // a comment
  maj3 U_78 (.c(\g$90 ), .b(\g$75 ), .a(\g$65 ), .O(n92));  // a comment
  (* keep *) xor2 \inst$95  (.b(1'b0), .O(\g$109 ), .a(n81));
  (* keep *) xor3 u167 (.c(n180), .O(n181), .b(\n.170 ), .a(\n.149 ));  // a comment
  xor3 U_343 (.b(\g$331 ), .O(\g$357 ), .a(n324), .c(n356));
  xor3 \inst$372  (.a(\g$357 ), .b(n371), .c(n385), .O(\g$386 ));
  and2 U_186 (.a(x6[5]), .b(x1), .O(\g$200 ));
  maj3 u174 (.a(n155), .O(\n.188 ), .b(n165), .c(\n.186 ));
  maj3 U_29 (.b(w_27), .O(n43), .a(t2[2]), .c(w_41)); /* a comment */
  xor3 U_362 (.a(\g$347 ),
      .O(w_376), .c(w_375), .b(n371));
  maj3 \inst$100  (.c(\n.112 ),
      .a(\n.85 ), .O(w_114), .b(1'b0));
  inv \inst$381  (.O(\g$395 ), .a(\g$372 ));  // a comment
  (* keep *) and2 \inst$312  (.b(x5[1]),
      .a(x3), .O(n326));
  and2 \inst$233  (.b(1'b0), .a(\g$223 ), .O(\n.247 ));
  inv U_389 (.a(\n.388 ), .O(n403));
  (* keep *) xor3 U_401 (.O(n415), .c(\n.414 ), .a(n181), .b(\g$395 ));
  and2 U_183 (.b(x6[7]), .O(w_197), .a(x6[5])); /* a comment */
  xor3 U_299 (.c(\n.312 ), .b(n294), .O(\g$313 ), .a(w_284));
  (* keep *) maj3 U_235 (.b(1'b0), .a(w_225), .O(w_249), .c(\n.247 ));
  and2 \inst$122  (.a(x4), .b(x6[6]), .O(\g$136 ));
  (* keep *) xor3 u45 (.c(\g$58 ), .a(t0[2]), .O(\n.59 ), .b(\g$47 ));
  and2 \inst$153  (.b(x5[1]), .a(x0), .O(w_167));
  maj3 u359 (.c(w_370), .O(w_373), .b(n371), .a(\n.343 ));
  xor3 \inst$203  (.a(1'b0),
      .O(\n.217 ), .c(\g$215 ), .b(\g$200 ));
  assign e0[3] = \n.429 ;
  maj3 u178 (.O(\n.192 ), .c(\n.190 ), .a(w_159), .b(w_167));  // a comment
  maj3 \inst$350  (.a(w_335), .O(\g$364 ), .b(n359), .c(\g$362 ));
  maj3 \inst$410  (.O(\g$424 ), .c(\n.422 ), .b(w_399), .a(n189));
  and2 U_316 (.a(x4),
      .O(\n.330 ), .b(x5[1])); /* a comment */
  (* keep *) and2 u189 (.a(1'b0), .b(1'b0), .O(\n.203 ));  // a comment
  xor3 U_111 (.a(\n.97 ), .O(n125), .b(\g$105 ), .c(n124));  // a comment
  (* keep *) maj3 u394 (.c(n406), .O(\n.408 ), .a(\g$173 ), .b(\n.391 ));
  and2 u281 (.b(x6[6]), .a(x2), .O(\g$295 )); /* a comment */
  xor3 U_28 (.O(\n.42 ), .c(w_41), .b(w_27), .a(\t2[2] ));  // a comment
  xor3 \inst$143  (.c(n156),
      .O(\g$157 ), .b(\g$135 ), .a(n127)); /* a comment */
  (* keep *) tie0 U_345 (.O(n359));  // a comment
  maj3 \inst$396  (.a(\n.175 ),
      .b(\g$392 ), .c(\n.408 ), .O(\g$410 ));
  (* keep *) xor3 \inst$341  (.b(\n.330 ), .c(w_354), .O(\g$355 ), .a(n323));
  (* keep *) xor3 \inst$293  (.O(\g$307 ), .b(1'b0), .a(w_278), .c(w_306));  // a comment
  maj3 u249 (.c(n261), .a(\g$239 ), .b(\n.243 ), .O(\n.263 ));
  xor3 \inst$51  (.b(n50), .O(\g$65 ), .a(\n.40 ), .c(n64));
  (* keep *) and2 u37 (.a(x0),
      .b(x6[1]), .O(\g$51 ));  // a comment
  inv U_382 (.O(\g$396 ), .a(n374)); /* a comment */
  maj3 \inst$32  (.O(\n.46 ),
      .b(t0[1]), .a(1'b0), .c(n43));  // a comment
  maj3 \inst$204  (.a(1'b0), .b(\g$200 ), .O(\n.218 ), .c(\g$215 ));
  (* keep *) and2 U_60 (.O(w_74), .a(x3), .b(x6[4]));
  xor3 U_81 (.a(\g$69 ), .O(n95), .b(\g$77 ), .c(n94));  // a comment
  (* keep *) and2 \inst$117  (.O(w_131), .a(x5[0]), .b(\x6[6] ));
  (* keep *) and2 \inst$59  (.O(w_73), .a(x5[0]), .b(x6[4]));
  (* keep *) xor2 \inst$258  (.b(1'b0),
      .O(\n.272 ), .a(w_246));
  (* keep *) xor3 \inst$85  (.a(n72),
      .O(n99), .c(w_98), .b(\n.79 )); /* a comment */
  and2 U_9 (.a(x3), .O(n23), .b(x1));
  (* keep *) xor3 u262 (.c(\g$275 ), .O(w_276), .b(1'b0), .a(w_250));
  (* keep *) maj3 u134 (.O(\n.148 ), .b(n138), .c(\n.146 ), .a(\n.117 ));
  and2 U_313 (.b(x5[1]), .a(x2), .O(n327));
  xor3 \inst$364  (.a(n349), .b(n371), .O(\g$378 ), .c(\n.377 ));
  inv \inst$388  (.a(\g$386 ), .O(n402));
  and2 U_207 (.O(\n.221 ), .a(x6[5]), .b(x6[1]));
  xor3 u139 (.c(w_152), .O(\g$153 ), .a(n123), .b(w_133));  // a comment
  tie0 u40 (.O(n54));  // a comment
  and2 U_348 (.b(n359), .O(\g$362 ), .a(\n.333 )); /* a comment */
  and2 u11 (.a(\x6[2] ), .b(x1), .O(t1)); /* a comment */
  maj3 U_140 (.a(n123), .b(w_133), .c(w_152), .O(\n.154 ));
  and2 U_120 (.b(\x6[6] ), .a(x6[2]), .O(w_134));
  and2 \inst$282  (.O(\g$296 ),
      .a(x6[2]), .b(x6[6]));
  inv u387 (.O(w_401), .a(w_384));
  (* keep *) xor3 u289 (.O(\n.303 ), .b(1'b0), .a(w_274), .c(\g$302 ));
  xor3 u190 (.c(\n.203 ), .b(1'b0), .a(1'b0), .O(n204));  // a comment
  xor3 U_127 (.b(n138), .O(n141), .a(w_111), .c(\n.140 ));
  (* keep *) maj3 \inst$406  (.b(\n.397 ), .a(\n.185 ), .c(\g$418 ), .O(\g$420 )); /* a comment */
  maj3 U_199 (.c(\g$211 ), .O(\g$213 ), .b(1'b0), .a(1'b0));  // a comment
  maj3 \inst$294  (.O(\n.308 ), .b(1'b0), .a(w_278), .c(w_306));  // a comment
  (* keep *) maj3 \inst$212  (.a(n204), .b(1'b0), .O(n226), .c(\n.224 )); /* a comment */
  maj3 u243 (.c(w_255), .b(1'b0), .a(w_233), .O(\g$257 ));  // a comment
  xor3 \inst$374  (.c(n387), .b(n371), .O(\n.388 ), .a(\g$358 ));  // a comment
  maj3 u182 (.O(w_196),
      .a(\g$162 ), .c(\n.194 ), .b(\g$169 ));
  and2 U_151 (.O(n165), .b(\x5[1] ), .a(x2));
  and2 \inst$256  (.a(\x6[5] ), .O(w_270), .b(x6[3]));
  (* keep *) maj3 \inst$220  (.c(\n.232 ), .b(1'b0), .O(\n.234 ), .a(\g$212 ));
  xor3 \inst$141  (.b(w_134), .c(\n.154 ), .O(n155), .a(n125));  // a comment
  and2 U_92 (.O(\g$106 ), .a(x4), .b(x6[3]));
  (* keep *) maj3 U_330 (.c(\n.342 ), .O(n344), .a(w_311), .b(n332));
  xor3 \inst$268  (.a(\n.256 ), .O(\n.282 ), .b(1'b0), .c(\n.281 ));
  xor3 u270 (.b(w_266), .a(\g$258 ), .c(\g$283 ), .O(w_284)); /* a comment */
  maj3 U_271 (.O(\n.285 ), .a(\g$258 ), .c(\g$283 ), .b(w_266));  // a comment
  maj3 \inst$290  (.b(1'b0), .c(\g$302 ), .a(w_274), .O(\g$304 ));
  xor3 u391 (.a(n171), .c(1'b1), .b(\n.390 ), .O(e0[15]));
  and2 U_229 (.O(\n.243 ), .b(x6[4]), .a(x4)); /* a comment */
  maj3 \inst$86  (.O(\n.100 ), .c(w_98), .a(n72), .b(\n.79 ));
  (* keep *) xor3 u223 (.O(\g$237 ),
      .c(n236), .b(w_220), .a(\n.217 ));
  inv \inst$386  (.O(w_400), .a(w_382));
  (* keep *) maj3 \inst$251  (.c(\n.263 ), .b(n244), .a(\g$240 ), .O(w_265));
  (* keep *) xor3 u43 (.a(\n.32 ), .c(\n.56 ), .O(n57), .b(n54));
  and2 \inst$13  (.O(w_27), .b(x1), .a(x4));  // a comment
  xor3 \inst$301  (.O(w_315), .b(\g$295 ), .c(w_314), .a(\n.286 ));
  xor3 u177 (.b(w_167), .c(\n.190 ), .O(\g$191 ), .a(w_159));
  xor3 \inst$236  (.O(w_250), .c(w_249), .b(1'b0), .a(\n.227 ));
  maj3 u144 (.a(n127), .b(\g$135 ), .c(n156), .O(\n.158 ));
  (* keep *) and2 \inst$227  (.O(\n.241 ),
      .b(x6[4]), .a(x6[2]));  // a comment
  xor3 U_272 (.O(\n.286 ), .c(\n.285 ), .b(\n.267 ), .a(w_260)); /* a comment */
  xor3 U_213 (.c(n226), .b(1'b0), .a(n206), .O(\n.227 ));
  (* keep *) xor3 \inst$219  (.c(\n.232 ), .b(1'b0), .O(w_233), .a(\g$212 ));
  xor3 \inst$200  (.c(\g$213 ),
      .b(w_199), .O(\n.214 ), .a(w_197)); /* a comment */
  inv U_378 (.O(\g$392 ), .a(\n.365 ));
  xor3 U_321 (.b(n332),
      .O(w_335), .a(\n.303 ), .c(\g$334 ));
  xor3 u22 (.a(t3[6]), .O(w_36), .c(\t0[3] ), .b(t2[1])); /* a comment */
  (* keep *) xor3 U_101 (.a(\g$87 ),
      .c(w_114), .O(w_115), .b(1'b0)); /* a comment */
  (* keep *) xor3 \inst$234  (.c(\n.247 ), .b(1'b0), .O(\g$248 ), .a(w_225));
  xor3 U_276 (.O(\n.290 ), .c(\n.289 ), .a(w_264), .b(\g$269 ));  // a comment
  (* keep *) maj3 \inst$356  (.c(\g$368 ),
      .O(w_370), .b(w_360), .a(\n.341 ));
  maj3 U_136 (.b(w_131), .O(n150), .a(\n.119 ), .c(\n.148 ));
  and2 \inst$118  (.a(x3), .b(\x6[6] ), .O(\g$132 ));
  xor3 U_225 (.O(\g$239 ), .b(\n.221 ), .a(\n.218 ), .c(\n.238 ));
  maj3 \inst$21  (.O(t0[3]),
      .a(\g$16 ), .c(\g$33 ), .b(n23));
  and2 \inst$87  (.a(\x5[0] ), .O(\g$101 ), .b(x6[3])); /* a comment */
  and2 u280 (.a(x3), .O(n294), .b(x6[6]));
  xor3 u329 (.b(n332), .O(\n.343 ), .a(w_311), .c(\n.342 ));
  xor2 U_287 (.O(n301), .a(\n.272 ), .b(1'b0));
  xor3 U_242 (.c(w_255), .O(\n.256 ), .b(1'b0), .a(w_233));
  (* keep *) and2 U_2 (.b(x6[7]), .O(\g$16 ), .a(x2));
  (* keep *) maj3 U_168 (.a(\n.149 ), .O(w_182), .c(n180), .b(\n.170 )); /* a comment */
  and2 \inst$93  (.O(\g$107 ), .a(x6[5]), .b(\x6[3] ));
endmodule
