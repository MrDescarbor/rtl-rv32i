# Regression baseline

Command: python run.py --wave --xc7

| Top | Passing checks |
|---|---|
| single | 41/41 selected rv32ui programs and hazards.S |
| pipeline | 41/41 selected rv32ui programs and hazards.S |

The pipeline hazard program takes 22 cycles through halt, including two
load-use stalls and one redirect. The single-cycle version takes 15 cycles.
These counts include halt handling and do not measure throughput.

Yosys xc7 mapping of pipeline alone uses 1,109 LUT2..LUT6 primitives,
337 flip-flops and 12 RAM32M primitives. Instruction and data memory
are external. No placement, routing, timing or physical CDC sign-off.
