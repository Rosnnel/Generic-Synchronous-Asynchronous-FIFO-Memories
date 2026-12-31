# Synchronous and asynchronous FIFO memories in Verilog

When a circuit acquires a sequence of samples, the time available to process one sample is determined by the interval between acquisitions. If the receiving circuit is still processing the previous sample when a new one arrives, the new value has to be stored. If several samples arrive during this interval, their order must also be preserved.

A **first-in, first-out** (FIFO) memory allows the first word written to be the first word read. Consider three samples whose values are 12, 8 and 15, acquired in that order. After the receiving circuit reads 12, the next value available to it must be 8, even if a fourth sample has already been written.

Two addresses are required to keep track of these operations. The write pointer identifies the position where the next word will be stored and the read pointer identifies the oldest word that has yet to be read. The way in which the two controllers exchange this information depends on whether they use the same clock.

## Synchronous FIFO

In the [synchronous implementation](SFIFO/SFIFO.v) both controllers use the same clock. At the active edge, a write request is accepted if there is room for another word, and a read request is accepted if there is a word available. Only the pointer associated with an accepted operation advances, so both pointers can advance on the same edge.

After the last position is reached, the next address is again zero. For instance, in a memory with eight positions, the address bits of both pointers are zero after reset. They will also be zero after eight writes with no intervening reads. An additional bit in each pointer allows the controllers to distinguish these two conditions. In the figure, the lower bits select the memory locations, whereas the complete pointers are used to determine whether the FIFO is empty or full.

<img width="1069" height="813" alt="Synchronous FIFO with read and write controllers sharing a common clock" src="https://github.com/user-attachments/assets/1ecde9aa-aa58-4439-a28d-9f6c8fd85de4" />

## Asynchronous FIFO

When the clocks are independent, a change in the write pointer can occur close to an active edge of the read clock. In a binary counter, several bits can change during a single increment. For example, the transition from three to four changes the three least significant bits from `011` to `100`. Sampling these bits while they are changing may produce a value that corresponds to neither position.

In the [asynchronous implementation](AFIFO/AFIFO.v), the binary pointers are used locally to address the memory. For transmission to the other clock domain, each pointer is represented in Gray code, in which successive counts differ by one bit. The two paths used to transfer the pointer information are shown in the following figure.

The [read controller](AFIFO/AFIFORDcontrol.v) uses two successive registers clocked by the read clock to synchronize the Gray write pointer. As a result, when a word is written to an empty FIFO, the word can already be in memory while the read controller still indicates that the FIFO is empty. Similarly, the [write controller](AFIFO/AFIFOWRcontrol.v) has to receive the synchronized read pointer before it can recognize that space has become available in a full FIFO.

<img width="1137" height="807" alt="Dual-clock SRAM and pointer synchronization in each clock domain" src="https://github.com/user-attachments/assets/2e1e061f-524d-4cd5-815c-6d839b925f01" />

## Selection of the memory depth

The required number of positions depends on the largest difference between the number of words written and the number of words read. For instance, a system writing one byte every microsecond generates eight bytes during an 8 µs interval. If the receiving system reads one byte every two microseconds, it can remove up to four bytes in the same interval. The remaining bytes occupy positions in the FIFO. The actual occupancy depends on the initial conditions, the relative clock phase and the time required to synchronize the pointers. If this difference in rates is sustained indefinitely, any finite memory will eventually fill. The following figures illustrate how the duration of a burst affects the required capacity. Both implementations use power-of-two depths.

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
