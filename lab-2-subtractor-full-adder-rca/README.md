# Lab 2 · Subtractor, full adder and ripple-carry adder

This lab builds four-bit arithmetic from one-bit circuits. The board demonstration uses the adder. The subtractor exercises the same structural idea with a borrow chain in simulation.

## Trace the arithmetic

| Part | Source | Signal to follow |
|---|---|---|
| One-bit addition | [full_adder.v](full_adder.v) | Sum is the parity of A, B and Cin. Cout is high when at least two inputs are high. |
| Four-bit addition | [rca_4bit.v](rca_4bit.v) | The low stage takes external Cin. Its carry feeds bit 1, then bit 2, then bit 3. |
| One-bit subtraction | [full_subtractor.v](full_subtractor.v) | Difference is the low bit of A − B − Bin. Bout requests a borrow when A cannot cover B plus Bin. |
| Four-bit subtraction | [subtractor_4bit.v](subtractor_4bit.v) | A borrow from a lower column enters the next column. The last borrow indicates unsigned underflow. |

For 1111 + 0001 with Cin=0, bit 0 produces sum 0 and carry 1. Each higher column receives that carry and produces another 0 and carry 1. The four-bit sum is 0000 and Cout is 1. This example exposes the carry dependency that motivates the faster architectures in Lab 4. For subtraction, 0000 − 0001 wraps to 1111 with a final borrow of 1.

## FPGA demonstration

The Nexys board uses SW[7:4] for A, SW[3:0] for B and SW8 for Cin. LED[3:0] show Sum and LED4 shows Cout. Set SW[7:4] to 1111, SW[3:0] to 0001 and SW8 low. LED4 should be the only illuminated result LED. The circuit is combinational, so a switch change propagates through the carry chain without requiring a clock or start button. The course folder contains built adder bitstreams.

## Verification and source selection

Use [tb_rca_4bit.v](tb_rca_4bit.v) with the full_adder and rca_4bit modules. It includes zero, ordinary addition, a carry through all four bits and an asserted Cin. It compares the five-bit combination of Cout and Sum with the expected value. [tb_subtractor_4bit.v](tb_subtractor_4bit.v) exercises the borrow chain separately. The adder4/adder_1 and subtractor_4/subtractor files are alternate module families; select a single matching implementation when building a Vivado project. The variants directory preserves other revisions.

**Interview walkthrough.** “I started with a one-bit truth table, chained four instances, and verified the internal carries in simulation. On the board, 15 plus 1 made the four sum LEDs go dark and the carry LED light up.”
