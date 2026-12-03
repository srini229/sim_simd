// A full adder of two cells: the sum and the carry of a + b + c
module fa (a, b, c, s, co);
  input a, b, c;
  output s, co;
  xor3 u1 (.a(a), .b(b), .c(c), .O(s));
  maj3 u2 (.a(a), .b(b), .c(c), .O(co));
endmodule
