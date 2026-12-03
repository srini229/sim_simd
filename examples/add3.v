// Error miter of a 3-bit adder and its lower-part OR adder (2 low bits):
// e = (a + b) - loa(a, b) in two's complement, e[4] the sign. Written by loa.py 3 2.
module add3_miter (a, b, e);
  input [2:0] a, b;
  output [4:0] e;
  wire [3:0] s, t, nt;  // the exact sum, the approximate sum and its complement
  wire [3:1] c, d;      // the carries of the two adders
  wire [4:1] x;      // the carries of the subtraction
  // the exact adder
  xor2 s0 (.a(a[0]), .b(b[0]), .O(s[0]));
  and2 c1 (.a(a[0]), .b(b[0]), .O(c[1]));
  xor3 s1 (.a(a[1]), .b(b[1]), .c(c[1]), .O(s[1]));
  maj3 c2 (.a(a[1]), .b(b[1]), .c(c[1]), .O(c[2]));
  xor3 s2 (.a(a[2]), .b(b[2]), .c(c[2]), .O(s[2]));
  maj3 c3 (.a(a[2]), .b(b[2]), .c(c[2]), .O(c[3]));
  assign s[3] = c[3];
  // the approximate adder
  or2  t0 (.a(a[0]), .b(b[0]), .O(t[0]));
  or2  t1 (.a(a[1]), .b(b[1]), .O(t[1]));
  and2 d2 (.a(a[1]), .b(b[1]), .O(d[2]));
  xor3 t2 (.a(a[2]), .b(b[2]), .c(d[2]), .O(t[2]));
  maj3 d3 (.a(a[2]), .b(b[2]), .c(d[2]), .O(d[3]));
  assign t[3] = d[3];
  // e = s - t = s + ~t + 1
  inv  n0 (.a(t[0]), .O(nt[0]));
  xor3 e0 (.a(s[0]), .b(nt[0]), .c(1'b1), .O(e[0]));
  maj3 x1 (.a(s[0]), .b(nt[0]), .c(1'b1), .O(x[1]));
  inv  n1 (.a(t[1]), .O(nt[1]));
  xor3 e1 (.a(s[1]), .b(nt[1]), .c(x[1]), .O(e[1]));
  maj3 x2 (.a(s[1]), .b(nt[1]), .c(x[1]), .O(x[2]));
  inv  n2 (.a(t[2]), .O(nt[2]));
  xor3 e2 (.a(s[2]), .b(nt[2]), .c(x[2]), .O(e[2]));
  maj3 x3 (.a(s[2]), .b(nt[2]), .c(x[2]), .O(x[3]));
  inv  n3 (.a(t[3]), .O(nt[3]));
  xor3 e3 (.a(s[3]), .b(nt[3]), .c(x[3]), .O(e[3]));
  maj3 x4 (.a(s[3]), .b(nt[3]), .c(x[3]), .O(x[4]));
  inv  e4 (.a(x[4]), .O(e[4]));
endmodule
