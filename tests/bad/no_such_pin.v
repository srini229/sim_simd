module m (a, b, e);
  input a, b;
  output e;
  and2 u1 (.a(a), .q(b), .O(e));
endmodule
