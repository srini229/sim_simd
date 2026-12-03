// f = (a | b) & (c | d), as three cells of gates.genlib
module orand (a, b, c, d, f);
  input a, b, c, d;
  output f;
  wire p, q;
  or2  u1 (.a(a), .b(b), .O(p));
  or2  u2 (.a(c), .b(d), .O(q));
  and2 u3 (.a(p), .b(q), .O(f));
endmodule
