// A test case of sim, written by gen.py.
/* The outputs are the bits of the error,
   in the order they are declared. */
module \case$1  (x0, x1, e0);
  output wire [0:1] e0;
  input signed [2:1] x1;
  wire [12:5] t1;
  wire [1:0] t0;
  input wire [0:7] x0;
  (* keep *) andn2 u3 (.b(t1[11]), .O(\g$13 ), .a(\n.11 ));
  xor2 \inst$5  (.a(t1[12]), .O(\n.15 ), .b(\g$13 ));
  assign {e0[0], e0[1]} = {\n.16 , n14};
  xor2 \inst$0  (.O(t1[12]), .a(x0[4]), .b(x0[7]));
  (* keep *) or2 \inst$1  (.b(\x0[7] ),
      .O(\n.11 ), .a(x0[4]));  // a comment
  (* keep *) and2 \inst$6  (.a(\n.15 ), .b(x0[2]), .O(\n.16 ));
  (* keep *) xor2 U_4 (.O(n14), .a(t1[12]), .b(\g$13 ));
  (* keep *) and2 \inst$2  (.O(t1[11]), .a(x0[4]), .b(x0[7])); /* a comment */
endmodule
