# RV32I

PC starts at zero. Separate instruction and data ports have combinational
reads and rising-edge byte writes. Supply naturally aligned accesses only.
FENCE needs no additional hardware on this in-order, unbuffered interface.
ECALL and EBREAK halt until reset. No CSR, interrupt or privileged trap handler.

From the repository root, run python rv32i/images.py to build word images.
The harness uses gp=1 at EBREAK for success. Upstream rv32ui excludes
ma_data (misalignment) and fence_i (Zifencei). This is a selected regression,
not architectural certification. The testbench uses 64 KiB of memory.
