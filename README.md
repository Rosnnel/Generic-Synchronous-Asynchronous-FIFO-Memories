# Synchronous and asynchronous FIFO memories in Verilog

When data are transferred between two systems, the time required to generate a word may be shorter than the time required to process it. A FIFO temporarily stores the words that have already been produced and allows the receiving system to read them in the same order. Its capacity determines how long this difference in transfer rates can be sustained.

## Synchronous FIFO

In the [synchronous implementation](SFIFO/SFIFO.v), both controllers use the same clock. A write request advances the write pointer if the memory has space available. A read request advances the read pointer if there is at least one word to read. Since the addresses wrap around, the additional pointer bit distinguishes a full memory from an empty one when the address bits are equal.

<img width="1069" height="813" alt="Synchronous FIFO with read and write controllers sharing a common clock" src="https://github.com/user-attachments/assets/1ecde9aa-aa58-4439-a28d-9f6c8fd85de4" />

## Asynchronous FIFO

If the two systems operate with independent clocks, each controller needs information about the position reached by the other one. In the [asynchronous implementation](AFIFO/AFIFO.v), each controller maintains a binary pointer to address the memory and generates its Gray representation to send to the other clock domain.

The [write controller](AFIFO/AFIFOWRcontrol.v) synchronizes the Gray read pointer before checking for a full FIFO. Similarly, the [read controller](AFIFO/AFIFORDcontrol.v) synchronizes the write pointer to determine when data are available. A word that has just been written can therefore take several read clock edges to become visible at the receiving end.

<img width="1137" height="807" alt="Dual-clock SRAM and pointer synchronization in each clock domain" src="https://github.com/user-attachments/assets/2e1e061f-524d-4cd5-815c-6d839b925f01" />

## Selection of the memory depth

For instance, a system writing one byte every microsecond generates eight bytes during an 8 µs interval. If the receiving system reads one byte every two microseconds, it can remove up to four bytes in the same interval. The remaining bytes occupy positions in the FIFO. The actual occupancy depends on the initial conditions, the relative clock phase and the time required to synchronize the pointers. Use power-of-two depths for these implementations.

<img width="1117" height="716" alt="Relationship between transfer rate, word width and burst length" src="https://github.com/user-attachments/assets/b43ad1fe-e34e-4333-9e3f-becb83ac15e5" />
<img width="963" height="301" alt="Example with an eight-position FIFO and two different transfer rates" src="https://github.com/user-attachments/assets/da3eb536-1d47-4e48-ac01-04570f4f02f5" />

## Simulation and verification

Run `make test` with Icarus Verilog and Make. The [self-checking testbench](tests/FIFOCheck.sv) fills the memory, attempts an additional write, reads all the stored words and attempts a read while empty. It also applies reset with a pending word and then performs five complete passes through the address space while both controllers operate.

The six configurations cover widths of 8 and 16 bits and depths from 4 to 1024 words. The two clock domains are exercised with the reader both faster and slower than the writer. These are functional tests. Physical implementation also requires clock-domain crossing and timing analysis.

The original waveforms illustrate the difference between accepting a request on a common edge and waiting for the synchronized pointer in the second domain.

<img width="1423" height="544" alt="Synchronous read and write requests and the resulting data" src="https://github.com/user-attachments/assets/ddd1a123-e7ea-4e6b-8423-2fd24b27f958" />
<img width="1407" height="568" alt="Asynchronous operation with separate read and write clocks" src="https://github.com/user-attachments/assets/f5b17708-06b1-4f30-aab1-b34f966fe72b" />

In the revised [dual-clock memory](AFIFO/DualClockSRAM.v), the array declaration spans positions zero through `Depth-1`. The top module passes `Depth` to the memory so that the controller and the storage array use the same number of positions.

## Hardware licence

Copyright © 2025 Rosnnel Moncada. This design is available under the [CERN Open Hardware Licence v2 — Strongly Reciprocal](LICENCE). The complete standard text matches the SPDX identifier in the HDL sources. Preserve the notices and follow the licence when distributing source or products.

The [earlier licence text](https://github.com/Rosnnel/Generic-Synchronous-Asynchronous-FIFO-Memories/blob/188819e3b804d17e1b4c125a73e66de3d5b992db/LICENCE) remains in the project history. This clarification does not withdraw existing permissions. Separate terms on other projects do not change this repository’s licence.
