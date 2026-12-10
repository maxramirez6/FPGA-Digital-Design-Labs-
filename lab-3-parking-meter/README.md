# Lab 3 · FPGA parking meter

A button press buys time, a one-second tick spends it, and a multiplexed seven-segment display shows the remaining balance. [parking_meter_top.v](parking_meter_top.v) connects the input, controller, datapath and output modules. It is the starting point for the board design.

## Follow a single coin

1. **Capture the press.** [input_module.v](input_module.v) sends each button and the 15-second preset switch through a [debouncer](debouncer.v). In the main implementation, two flip-flops synchronize the input. The sampled value must then remain different from the accepted level for 1,000,000 clocks (10 ms at 100 MHz). Comparing the accepted level with its previous sample creates a one-cycle pulse even if someone holds the button.
2. **Choose an operation.** [meter_controller.v](meter_controller.v) maps buttons 0–3 to 30, 120, 180 and 300 seconds. Preset has priority, then the highest-index asserted coin, then the countdown tick. The controller restarts the one-second interval after a preset or credit.
3. **Store the balance.** [meter_datapath.v](meter_datapath.v) holds seconds in a ten-bit register. Addition uses a wider intermediate so 950 + 120 can be recognized as 1070 before the register is capped at 999. That addition sets overflow. A preset clears it. The datapath reports whether the next balance will be zero, allowing the controller to change to EXPIRED on the same edge as the balance update.
4. **Display the result.** [binary_to_bcd.v](binary_to_bcd.v) converts seconds into hundreds, tens and ones. [output_module.v](output_module.v) selects one active-low anode at a time and drives the matching cathodes. The main design advances the digit every 100,000 clocks (1 ms). At zero, a separate counter blanks and restores the display every half-second.

## Implementation choices

USE_CLA selects the addition hardware at elaboration. One build lets Vivado infer an adder from the plus operator. The other instantiates [cla16.v](cla16.v), which computes propagate and generate signals within and across four-bit groups. The external behavior stays the same. The course project contains bitstreams for both builds. The active display path runs through output_module; Sevenseg.v contains separate display modules. The standalone Lab 2 arithmetic files are also present for reference.

## Show it working

Start at zero, press the 30-second button and hold it. The balance should jump once to 030, then tick to 029 after a second. Toggle the preset to load 015. Let it expire to see the flashing display. In simulation, [tb_input.v](tb_input.v) isolates input events, [tb_core.v](tb_core.v) compares the balance with a reference model, and [tb_top.v](tb_top.v) exercises the connected design. Shorter counter parameters make those behaviors practical to inspect in a waveform.

**Interview walkthrough.** “The tricky part was defining exactly what one physical press means. I synchronized and debounced it, then converted the rising edge into one credit event. Separating the controller from the balance register also let me swap adder architectures without changing the user interface.”
