module m (a, b, e);
  input a, b;
  output e;
  nand9 u1 (.a(a), .b(b), .O(e));
endmodule
