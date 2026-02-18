# JPEG (Area-Optimized Time-Sharing Architecture)

This project implements an 8x8 block-based JPEG encode/decode pipeline.

The main design objective is **AREA**.  
To minimize hardware cost, the architecture uses a **time-sharing data path**: shared blocks are reused across forward and inverse processing phases under FSM control instead of duplicating separate hardware.

## Design Goal

- Minimize area through module reuse
- Keep full JPEG-like transform flow in a single shared pipeline
- Throughput 800MB/s

## Top-Level Architecture

- `TOP_JPEG.v`: top data path and module integration
- `controller.v`: FSM-based global control  
  (`S_IDLE -> S_READ -> S_FORW -> S_WRITE -> S_INVR -> S_DONE`)

### Forward path

`DCT(1D) -> transpose memory -> DCT(2D) -> Quantization -> Zigzag -> RLE -> FIFO`

### Inverse path

`Decoder -> Concat -> Zigzag(inverse ordering) -> Dequantization -> IDCT(1D) -> transpose memory -> IDCT(2D)`

### Shared blocks for time-sharing

- `TPmem_sys.v` is reused by both 2D DCT and 2D IDCT phases
- `zigzag.v` supports both forward zigzag output and inverse row output
- Controller-driven `flow_sel` switches shared data path direction