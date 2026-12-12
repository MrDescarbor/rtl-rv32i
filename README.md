# RV32I

PC starts at zero. Separate instruction and data ports have combinational
reads and rising-edge byte writes. Supply naturally aligned accesses only.
FENCE needs no additional hardware on this in-order, unbuffered interface.
ECALL and EBREAK halt until reset. No CSR, interrupt or privileged trap handler.

From the repository root, run python images.py to build word images.
The harness uses gp=1 at EBREAK for success. Upstream rv32ui excludes
ma_data (misalignment) and fence_i (Zifencei). This is a selected regression,
not architectural certification. The testbench uses 64 KiB of memory.

## Windows x64

Use Python 3.11+ and Git. Run from this repository.

    python setup.py
    python run.py
    python run.py single --wave
    python run.py pipeline --wave

Add --xc7 for Xilinx 7-series mapping. Logs and VCD files are in build/.
