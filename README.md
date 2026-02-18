# JPEG RTL Design (Area-Optimized Time-Sharing Architecture)

This project implements an 8x8 block-based JPEG encode/decode pipeline in Verilog RTL.

The main design objective is **area reduction**.  
To minimize hardware cost, the architecture uses a **time-sharing data path**: shared blocks are reused across forward and inverse processing phases under FSM control instead of duplicating separate hardware.

## Design Goal

- Minimize logic area through module reuse
- Keep full JPEG-like transform flow in a single shared pipeline
- Use controller-driven phase switching for forward/inverse operations

## Directory Overview

- `RTL/design/`: JPEG RTL modules (core design)
- `sti/`: testbench and input vectors (`image_in_*.txt`)
- `matlab/`: vector generation, output reconstruction, and PSNR evaluation scripts

## Top-Level Architecture

- `TOP_JPEG.v`: top data path and module integration
- `controller.v`: FSM-based global control  
  (`S_IDLE -> S_READ -> S_FORW -> S_WRITE -> S_INVR -> S_DONE`)

### Forward path (compression)

`DCT(1D) -> transpose memory -> DCT(2D) -> Quantization -> Zigzag -> RLE -> FIFO`

### Inverse path (reconstruction)

`Decoder -> Concat -> Zigzag(inverse ordering) -> Dequantization -> IDCT(1D) -> transpose memory -> IDCT(2D)`

### Shared blocks for time-sharing

- `TPmem_sys.v` is reused by both 2D DCT and 2D IDCT phases
- `zigzag.v` supports both forward zigzag output and inverse row output
- Controller-driven `flow_sel` switches shared data path direction

## I/O and Data Format

- Input vectors: `sti/image_in_*.txt`
- Each line contains 8 pixels (8-bit each), packed as 64-bit hex
- Testbench: `sti/sti_JPEG.v`
  - Default input: `image_in_8.txt`
  - Finish condition: `controller_inst.cs == 3'b101`
  - Output file: `JPEG_Result8.txt` (8 decimal pixels per line)

## Simulation

No fixed simulator script is included.  
Compile all RTL files in `RTL/design/` together with `sti/sti_JPEG.v`, then run simulation with your toolchain (e.g., VCS, Questa, Xcelium, iverilog).

Typical flow:
1. Set `sti/sti_JPEG.v` as the top testbench
2. Compile `RTL/design/*.v` + `sti/sti_JPEG.v`
3. Run simulation and check `JPEG_Result8.txt`

## MATLAB Support

- `matlab/JPEG_CODEC_image_to_txt.m`: converts input TIFF images to Verilog stimulus text
- `matlab/JPEG_CODEC_Verilog_IO_JPEG.m`: reconstructs image from Verilog output and evaluates PSNR

## Default Parameters

- `IWIDTH = 8`
- `OWIDTH = 12`
