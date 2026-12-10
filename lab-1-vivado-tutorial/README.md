# Lab 1 · Vivado and the FPGA board

The lab introduces two different ways to observe hardware. In the board tutorial, a bitstream configured the Artix-7 FPGA to blink an LED. In the simulation tutorial, [FourFunctions.v](FourFunctions.v) let the same three inputs drive four different logic functions. The Verilog saved here belongs to the simulation exercise. The lab report records the bitstream-generation step and the blinking LED demonstration.

## Follow one signal through the code

Start with the three inversions of A, B and C. The next assignments combine those signals into terms that can be reused. The four final assignments connect those terms to outputs. Each continuous assignment describes wires and logic that respond whenever an input changes. There is no clock or stored state in this module.

| Output | Equivalent behavior | What to point out |
|---|---|---|
| O1 | A ? C : B | A selects which input reaches the output. |
| O2 | A AND B AND C | The B AND C term forces C high, so the other term then requires A. |
| O3 | (A AND NOT B) OR C | C alone can assert the output. |
| O4 | (A AND B) OR (NOT C AND NOT B) | Applying De Morgan's law exposes the two ways to assert O4. |

**Waveform example.** With A=0, B=1 and C=0, O1 follows B and the output tuple (O1,O2,O3,O4) is (1,0,0,0). Holding B and C fixed and raising A makes O1 follow C, while O4 rises because A and B are now both high. There are only eight possible input combinations, so a full truth-table check is practical.

## Explain the FPGA workflow

In Vivado, simulation exercises RTL with virtual inputs. For the board tutorial, synthesis mapped logic into FPGA resources, implementation placed and routed those resources, and bitstream generation produced the configuration loaded onto the board. The board's clock gives a blinking design a time reference. The captured FourFunctions module has no timing divider or LED interface.

**Interview walkthrough.** “I learned to check a design at two levels. I could predict the four combinational outputs and compare them with a waveform. On the board, generating and loading a bitstream let me observe an actual LED change.”
