# Systolic Array Matrix Multiplier

A SystemVerilog implementation of an N×N systolic array that multiplies two
matrices in hardware. Built for the AI Accelerators Hands-on HW Design lab.

## Features

- Parameterized size and width (`N_SIZE` = 5, `DATAWIDTH` = 16 by default)
- Synthesizable RTL in one file: `systolic_array.sv`
- `valid_in` / `valid_out` control signals
- Testbench that prints the input and output matrices

## How It Works

- Matrix A enters from the left, one value per row.
- Matrix B enters from the top, one value per column.
- Delay registers stagger the inputs so the right values meet in each PE.
- Each PE multiplies its two inputs and adds the result to a running sum.
- When the sums are done, the result matrix C is sent out one row at a time.

<img width="586" height="455" alt="Screenshot_14" src="https://github.com/user-attachments/assets/65f8e83a-af39-4634-ab07-185f34d0b8cc" />

![Waveform](docs/waveform.png)
