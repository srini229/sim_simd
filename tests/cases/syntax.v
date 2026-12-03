// Every form of Verilog that sim reads, in one small module.
/* A comment
   of two lines. */
(* top = 1, keep *)
module \syntax$top (a, b, \c.d , v, w, lo, e);
  input a, b;                    // two names in one declaration
  input wire \c.d ;              // an escaped name ends at the blank
  input [2:0] v;                 // v[0] is the least significant bit
  input wire signed [0:1] w;     // here w[1] is
  output [1:0] lo;               // the bits of the error: lo[0], lo[1],
  output wire signed [2:5] e;    // then e[5], e[4], e[3] and e[2], the sign
  wire n1, n2, n3;
  wire [3:0] t, k;
  wire [0:2] j;
  wire [7:0] d;
  wire signed [3:0] sb;
  assign k = 4'hA;               // k[3] and k[1] are 1
  assign j = 3'o5;               // j[0] and j[2] are 1
  assign d = 8'd200;             // d[7], d[6] and d[3] are 1
  assign sb = 4'sb1010;          // sb[3] and sb[1] are 1
  and2 u1 (.a(a), .b(b), .O(n1));
  (* keep *) xor3 \u$2 (.O(n2), .c(v[0]), .a(\c.d ), .b(w[0]));
  mux2 u3 (.s(v[1]),
           .a(n1),
           .b(n2), .O(t[0]));
  or2 u4 (.a(t[0]), .b(1'b0), .O(t[1]));              // a constant on a pin
  inv u5 (.a(\v[2] ), .O(t[2]));                      // the escaped name of a bit
  maj3 u6 (.a({w[1]}), .b(t[1]), .c(t[2]), .O(t[3])); // a concatenation of one bit
  and2 u7 (.a(k[1]), .b(t[3]), .O(n3));
  /* gates may come before the nets they read */
  andn2 u10 (.a(n5), .b(n4), .O(n6));
  or2 u9 (.a(d[3]), .b(sb[0]), .O(n5));
  xor2 u8 (.a(j[1]), .b(n3), .O(n4));
  assign lo = t[1:0];
  assign {e[5], e[4]} = {n6, n2};
  assign e[2:3] = 2'B01;                              // e[3] is 1, e[2] is 0
endmodule

module unused (a);   // only the first module is read
  input a;
endmodule
