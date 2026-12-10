# Lab 5 · Eight-bit sequential signed multiplier

The core accepts two signed eight-bit operands and produces a signed 16-bit result using one shift-and-add step per multiplier bit. [signed_multiplier.v](signed_multiplier.v) connects the [controller](multiplier_controller.v) to the [datapath](multiplier_datapath.v). The same arithmetic hardware is reused for eight cycles.

## Trace a transaction

| Edge | Control and registers | Why it matters |
|---|---|---|
| E0 | IDLE accepts start. Load the operand magnitudes into M and Q, clear ACC and count, and save the XOR of the sign bits in neg. | The core now owns a snapshot of its inputs. The nine-bit magnitude conversion can represent +128 for an input of −128. |
| E1–E8 | In RUN, Q[0] decides whether ACC receives ACC + M. M shifts left and Q shifts right. A three-bit counter identifies iterations 0 through 7. | Each original multiplier bit gets one chance to contribute to the product. Changes on external operands or new start pulses cannot alter the operation. |
| E9 | DONE writes ACC or its two's-complement negative to P, returns to IDLE and sets done_flag. | The last addition from E8 is already in ACC. The product remains available, and done_flag stays high until reset or another accepted start. |

For −13 × 7, the magnitudes start as M=13 and Q=7 (binary 00000111). The first three steps add 13, 26 and 52, yielding ACC=91. The remaining five steps see zero multiplier bits. At E9 the stored sign makes P=−91 (0xFFA5). At 100 MHz, E0 to E9 takes 90 ns once start is accepted; human button filtering adds time before acceptance.

## FPGA inputs, outputs and implementation

[multiplier_board_top.v](multiplier_board_top.v) samples the switches through two register stages. Set A on SW[15:8] and B on SW[7:0] and let them settle before pressing the center button. The debounced rising edge launches one operation. The upper button resets the core. LED[15:0] show the product, LED16_R indicates busy, and LED16_G indicates done_flag. Busy lasts too briefly to rely on seeing it by eye; the waveform shows that interval, while the result and green completion indication persist.

The saved routed utilization report lists **87 slice LUTs, 143 slice registers and zero DSPs**. At a 10 ns clock period the worst setup slack was **+5.583 ns** on a counter path inside the start-button filter. The accumulator feedback path separately had **+7.650 ns** setup slack. The architectural operation takes nine clock intervals, but each individual register-to-register update must still meet one clock period.

## Verification and interview example

[tb_core.v](tb_core.v) checks each iteration against a reference, tries another start while busy, tests reset during an operation, and includes all 65,536 pairs of eight-bit input patterns. The testbench can use multiplication as an independent reference. [tb_board.v](tb_board.v) exercises the board wrapper and button handling. The saved implementation evidence establishes routed timing and utilization; a live board observation is a separate demonstration.

**Interview walkthrough.** “I separated scheduling from arithmetic. The controller decides when to load, step and commit, and the datapath reuses one accumulator for eight bits. The two edge cases I would show are −128, which needs a wider magnitude conversion, and the last iteration, whose contribution must be stored before sign correction.”
