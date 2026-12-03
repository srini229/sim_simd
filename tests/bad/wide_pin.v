module m (v, b, e);
  input [1:0] v;
  input b;
  output e;
  and2 u1 (.a(v), .b(b), .O(e));
endmodule
