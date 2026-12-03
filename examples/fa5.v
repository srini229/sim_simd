// A full adder of five gates: x = a ^ b, s = x ^ c, g = a & b, p = x & c, co = g | p
module fa5 (a, b, c, s, co);
  input a, b, c;
  output s, co;
  wire x, g, p;
  xor2 u1 (.a(a), .b(b), .O(x));
  xor2 u2 (.a(c), .b(x), .O(s));
  and2 u3 (.a(a), .b(b), .O(g));
  and2 u4 (.a(c), .b(x), .O(p));
  or2  u5 (.a(g), .b(p), .O(co));
endmodule
