// A module that sim reads: the bad libraries are tried on it.
module m (a, b, e);
  input a, b;
  output e;
  and2 u1 (.a(a), .b(b), .O(e));
endmodule
