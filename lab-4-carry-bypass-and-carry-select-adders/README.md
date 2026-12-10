# Lab 4 · Carry-bypass and carry-select adders

Three circuits compute the same sum but handle the wait for an incoming carry differently. The 60-bit registered designs measure that tradeoff on an FPGA. A separate eight-bit carry-bypass design fits a live demonstration onto the board switches and LEDs.

| Architecture | Implementation | Carry decision |
|---|---|---|
| Carry bypass | [cba.v](cba.v) | Four-bit blocks ripple internally. If all four A XOR B bits are 1, a multiplexer passes the incoming carry directly across the group. |
| Carry select | [csa.v](csa.v) | Each four-bit group computes candidates for Cin=0 and Cin=1 in parallel. The actual carry selects a sum and carry together. |
| Variable-width carry select | [vwcsa.v](vwcsa.v) | Reuses the same selection stage with widths 4 through 11, totaling 60 bits. Later, wider groups can develop their candidates while the carry travels through earlier selectors. |

## Board demonstration

Select cba_board as top. SW[15:8] and SW[7:0] are eight-bit operands and Cin is tied low. LED[7:0] show the sum, LED8 shows the outgoing carry, and LED[15:9] are tied low. For 0xFF + 0x01, expect LED8 on and the low eight LEDs off. The saved cba_board bitstream corresponds to this switch-driven demonstration.

## What the routed timing reports show

For timing analysis, each registered top captures A, B and Cin on one edge and captures the combinational result on the following edge. Positive setup slack means the path met the requested period; negative slack gives the size of the miss.

| Registered top | Clock constraint | Worst setup slack |
|---|---:|---:|
| cba_registered | 10 ns | −3.397 ns |
| csa_registered | 10 ns | +2.419 ns |
| vwcsa_registered | 10 ns | +2.841 ns |
| cba_registered, separate implementation run | 15 ns | +0.949 ns |

These values come from the saved post-route worst-path reports. In the three 10 ns builds, variable-width carry select had the largest setup margin. Its advantage over fixed-width carry select in these runs was 0.422 ns. Precomputing both possibilities uses additional arithmetic logic; the timing table alone does not measure its area cost.

## Verification and interview example

[tb_lab4.v](tb_lab4.v) contains the arithmetic and registered-wrapper checks. [tb_board.v](tb_board.v) exercises the switch and LED mapping. [tb_waveforms.v](tb_waveforms.v) drives representative widths and captures cases such as an all-ones operand plus one. For a clean simulation, use the top-level files for one testbench and avoid importing duplicate definitions from variants.

**Interview walkthrough.** “I held the arithmetic function and register boundaries constant and changed how carries travel. On the same 10 ns target, the bypass version missed setup by 3.397 ns, while both carry-select versions met timing. The eight-bit board demo made the carry visible; the routed 60-bit results let me compare performance.”
