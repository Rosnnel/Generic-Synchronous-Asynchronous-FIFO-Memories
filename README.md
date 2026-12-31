# SFIFO and AFIFO · Synchronous and asynchronous FIFO memories in Verilog

SFIFO and AFIFO are parameterizable first-in, first-out (FIFO) memories that transfer data between digital circuits while preserving the order in which the words are written. SFIFO uses a common clock for reading and writing. AFIFO allows the two circuits to operate with independent clocks. The width of each word and the number of storage locations can be selected in both descriptions.

A FIFO allows the circuit that generates the data to continue writing while the receiving circuit processes a previous word. If the values 12, 8 and 15 are written in that order, the first read returns 12. The next word available to the reader is 8, even if another word has been written in the meantime.

## Synchronous memory

In [SFIFO](SFIFO/SFIFO.v), the write pointer identifies the location that will receive the next word. The read pointer identifies the oldest word that has yet to be read. At the active clock edge, a write request is accepted if there is space available and a read request is accepted if there is a word to read. Each pointer advances when its corresponding request is accepted.

In a memory with eight positions, both addresses are zero after reset. After eight writes with no intervening reads, the write address returns to zero while the read address has remained at zero. The same addresses are therefore obtained for an empty memory and for a full one. As shown in the diagram, the controllers use one additional bit in each pointer to distinguish these two conditions.

<img width="1069" height="813" alt="Synchronous FIFO with read and write controllers sharing a common clock" src="https://github.com/user-attachments/assets/1ecde9aa-aa58-4439-a28d-9f6c8fd85de4" />

## Asynchronous memory

In [AFIFO](AFIFO/AFIFO.v), the controllers address the [dual-clock memory](AFIFO/DualClockSRAM.v) using binary pointers. To determine whether a word is available, the read controller also needs the position reached by the writer. Similarly, the write controller needs the position reached by the reader to determine whether there is room for another word.

Several bits of a binary pointer can change during one increment. For instance, when the count changes from three to four the three least significant bits change from `011` to `100`. To transfer the pointer to the other clock domain, a Gray code representation is generated in which successive counts differ by one bit.

The two synchronization paths are shown in the following figure. The [read controller](AFIFO/AFIFORDcontrol.v) synchronizes the Gray write pointer through two registers driven by the read clock. The [write controller](AFIFO/AFIFOWRcontrol.v) performs the corresponding operation on the Gray read pointer using the write clock.

<img width="1137" height="807" alt="Dual-clock SRAM and pointer synchronization in each clock domain" src="https://github.com/user-attachments/assets/2e1e061f-524d-4cd5-815c-6d839b925f01" />

When a word is written to an empty FIFO, the data may already be in memory while the read controller still indicates that the FIFO is empty. A similar delay occurs between reading a word from a full FIFO and the write controller detecting that space is available.

## Selection of the depth

The required depth depends on the maximum number of words that remain in memory during a transfer. A circuit that writes one byte every microsecond produces eight bytes in 8 µs. A receiver that reads one byte every two microseconds can remove up to four bytes during that interval. The actual number of pending words also depends on the initial occupancy, the phase of the clocks and the time required to synchronize the pointers.

The following figures illustrate the effect of the transfer rates and the duration of a burst on memory occupancy. If the average write rate exceeds the average read rate indefinitely, any finite memory will eventually fill.

<img width="1117" height="716" alt="Relationship between transfer rate, word width and burst length" src="https://github.com/user-attachments/assets/b43ad1fe-e34e-4333-9e3f-becb83ac15e5" />
<img width="963" height="301" alt="Example with an eight-position FIFO and two different transfer rates" src="https://github.com/user-attachments/assets/da3eb536-1d47-4e48-ac01-04570f4f02f5" />

Both implementations use power-of-two depths. In AFIFO, the parameter `Depth` is passed to the storage array as well as the controllers. The valid locations of the array extend from zero through `Depth-1`.

## Verification

With Make and Icarus Verilog installed, run `make test` from the root of the repository. The [testbench](tests/FIFOCheck.sv) fills the memory, attempts an additional write, reads all the words and requests another read while the FIFO is empty. It also applies reset with a word pending and performs five passes through the address space with both controllers in operation.

The six configurations include widths of 8 and 16 bits and depths ranging from 4 to 1024 words. The asynchronous tests include cases in which the read clock is faster than the write clock and cases in which it is slower. Timing and clock-domain crossing analysis are required for the physical implementation.

In the first waveform both controllers accept requests on the same clock. In the second, the delay between writing a word and detecting its availability can be observed on the read clock.

<img width="1423" height="544" alt="Synchronous read and write requests and the resulting data" src="https://github.com/user-attachments/assets/ddd1a123-e7ea-4e6b-8423-2fd24b27f958" />
<img width="1407" height="568" alt="Asynchronous operation with separate read and write clocks" src="https://github.com/user-attachments/assets/f5b17708-06b1-4f30-aab1-b34f966fe72b" />

## Hardware licence

Copyright © 2025 Rosnnel Moncada. This design is available under the [CERN Open Hardware Licence v2 — Strongly Reciprocal](LICENCE). The complete standard text matches the SPDX identifier in the HDL sources. Preserve the notices and follow the licence when distributing source or products.

The [earlier licence text](https://github.com/Rosnnel/Generic-Synchronous-Asynchronous-FIFO-Memories/blob/188819e3b804d17e1b4c125a73e66de3d5b992db/LICENCE) remains in the project history. This clarification does not withdraw existing permissions. Separate terms on other projects do not change this repository’s licence.
