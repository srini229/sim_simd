// Connections by position are not read.
module m (a, b, e);
  input a, b;
  output e;
  and2 u1 (a, b, e);
endmodule
