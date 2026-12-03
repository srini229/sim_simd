// The output of the gate is its own input.
module m (a, e);
  input a;
  output e;
  and2 u1 (.a(a), .b(e), .O(e));
endmodule
