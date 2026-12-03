module m (a, e);
  input a;
  output e;
  and2 u1 (.a(a), .b(nothing), .O(e));
endmodule
