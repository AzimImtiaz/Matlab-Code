# Project 04: 8086 Microprocessor Simulator

**Course:** EEE 363 – Microprocessor and Interfacing (Level-3 Term-II)

## Project overview

This project contains an assembler, a processor model and simple peripheral chips for the Intel 8086, all written in MATLAB. The simulator fetches real machine code from a 1 MB memory, decodes it byte by byte and updates registers and flags. Seven example programs run on it, from an array sum to a timer interrupt.

> **Scope.** This is an educational **subset** of the 8086, not a complete processor. It models what each instruction does, not how many clock cycles it takes. The supported instructions are listed below. Any other opcode stops the program with an error.

## Engineering problem statement

A microprocessor course teaches registers, addressing modes and interfacing chips separately. How do they work together when a key press travels through a port, a register and a lookup table to a display? And how can a simulator be trusted if nobody checks it against real hardware?

## Learning objectives

- Translate assembly instructions into machine code and back.
- Explain segmentation, addressing modes, the stack and the flags.
- Distinguish signed from unsigned comparison.
- Interface memory, a keypad, a display, a timer, an interrupt controller and a serial line.
- Verify a processor model against independent references.

## Engineering theory

**Registers.** Four general registers (AX, BX, CX, DX) can be used as 16-bit words or as two bytes each. SP and BP address the stack, SI and DI index memory. Four segment registers (CS, DS, SS, ES) select 64 KB windows. IP points to the next instruction.

**Flags.** Every arithmetic instruction records facts about its result: carry (CF), parity (PF), auxiliary carry (AF), zero (ZF), sign (SF) and overflow (OF). Conditional jumps read them.

**Instruction format.** Most instructions have an opcode, a ModRM byte that selects registers or an addressing mode, an optional displacement and an optional constant.

**Stack and subroutines.** CALL pushes the return address and RET pops it. A frame with BP gives each call its own arguments, which makes recursion possible.

**Interrupts.** The processor saves FLAGS, CS and IP and jumps through a table of 256 vectors at address 0. Hardware requests pass through the 8259, which decides on priority.

**Interfacing chips**

| Chip | Task | Implemented |
|---|---|---|
| 8255 PPI | Three 8-bit parallel ports | Mode 0, bit set/reset of port C |
| 8259 PIC | Interrupt priority, mask, end of interrupt | One chip, edge triggered, fixed priority |
| 8253 PIT | Three 16-bit down counters | Modes 0, 2, 3, binary, latch command |
| 8251-type UART | Serial frame with parity | Frame and receiver timing only, no registers |
| Memory | Even and odd banks, chip select | Address decoder for RAM and ROM |

## Mathematical derivations

**Physical address.** Shifting a segment by four bits gives 20 address bits:

```math
A = (16\,S + O) \bmod 2^{20}
```

**Carry and overflow.** For $`n`$-bit operands $`a`$ and $`b`$ and the stored result $`r = (a+b) \bmod 2^n`$:

```math
CF = [a+b \ge 2^n], \qquad OF = [\operatorname{sgn}a = \operatorname{sgn}b \ne \operatorname{sgn}r]
```

After CMP (which calculates $`a-b`$), $`CF=1`$ means $`a<b`$ for unsigned numbers. For signed numbers SF alone is wrong when the difference overflows, and overflow inverts the sign. The correct condition is therefore $`SF \ne OF`$.

**Serial clock tolerance.** The receiver restarts at every start edge and samples bit $`k`$ at $`(k-\tfrac12)(1+e)`$ bit periods. A fast receiver reads the stop bit too early if

```math
9.5\,(1+e) < 9 \;\Rightarrow\; e < -\frac{0.5}{9.5} = -5.26\,\%
```

A slow receiver first misses the last data bit: $`8.5(1+e) > 9`$, so $`e > 5.88\,\%`$ if the line is idle after the frame. With frames sent back to back, the stop bit sets the limit at +5.26 %.

## Governing equations

| Instruction | Operation |
|---|---|
| ADC | $`r = a + b + CF`$ |
| SBB | $`r = a - b - CF`$ |
| MUL (word) | $`DX{:}AX = AX \cdot b`$ |
| DIV (word) | $`AX = \lfloor DX{:}AX / b \rfloor,\; DX = \text{remainder}`$ |
| PUSH | $`SP \leftarrow SP-2,\; [SS{:}SP] \leftarrow x`$ |
| Timer, mode 2 and 3 | $`f_{out} = f_{clk}/N`$ |

## Variables and SI units

| Symbol | Meaning | Unit |
|---|---|---|
| $`S`$, $`O`$ | Segment and offset | 16-bit number |
| $`A`$ | Physical address | 20-bit number |
| $`N`$ | Timer reload value | clocks |
| $`f_{clk}`$, $`f_{out}`$ | Timer input and output frequency | Hz |
| $`e`$ | Relative clock error of the receiver | 1 |

## Assumptions and parameter selection

- Programs are loaded like DOS .COM files: all segments equal 0700h and the code starts at offset 100h.
- DOS functions 02h, 09h and 4Ch of INT 21h are emulated in MATLAB. No other operating system or BIOS service exists.
- One instruction (or one halted step) counts as one timer clock.
- The keypad has no contact bounce.
- Port addresses, memory sizes and the timer value of 100 are my own choices.

**Implemented instructions**

| Group | Instructions |
|---|---|
| Data transfer | MOV, XCHG, LEA, PUSH, POP, PUSHF, POPF, LAHF, SAHF, XLATB, IN, OUT |
| Arithmetic | ADD, ADC, SUB, SBB, CMP, INC, DEC, NEG, MUL, IMUL, DIV, IDIV, CBW, CWD, DAA, DAS, AAA, AAS, AAM, AAD |
| Logic, shifts | AND, OR, XOR, NOT, TEST, SHL/SAL, SHR, SAR, ROL, ROR, RCL, RCR |
| Strings | MOVS, CMPS, SCAS, LODS, STOS with REP, REPE, REPNE |
| Control | JMP, all 16 conditional jumps, LOOP, LOOPE, LOOPNE, JCXZ, CALL, RET, INT, INTO, IRET, HLT, NOP |
| Flags | CLC, STC, CMC, CLI, STI, CLD, STD |

**Not implemented:** LDS, LES, far jumps and calls, WAIT, ESC, LOCK, single-step trap, NMI, the undocumented opcodes, DMA and bus timing.

## System architecture

```mermaid
flowchart LR
  ASM["program.asm"] --> A["assemble8086<br/>labels, encoding"]
  A -->|bytes| M["1 MB memory"]
  M <--> CPU["Cpu8086<br/>fetch, decode, execute"]
  CPU <--> ALU["alu8086<br/>result and flags"]
  CPU <-->|"IN / OUT"| PPI["Ppi8255"]
  CPU <--> PIT["Pit8253"]
  CPU <--> PIC["Pic8259"]
  PIT -->|IRQ0| PIC
  PIC -->|vector| CPU
  PPI <--> K["keypad, 7-segment digit"]
```

## Implementation methodology

1. `assemble8086` repeats its pass over the source until no label moves, because short and near jumps differ in length.
2. `alu8086` is a pure function. It returns the result, the new flags and a mask of the flags that the instruction defines.
3. `Cpu8086` is a handle class. It fetches, decodes ModRM and executes one instruction per call of `step`.
4. Each peripheral is a small class with the methods `in` and `out`. `connect` maps it to port numbers.
5. The trace stores address, bytes, disassembled text, registers and flags of every instruction.

| Design decision | Reason |
|---|---|
| Execute machine code, not text | Decoding is part of the subject, and the bytes can be checked against another assembler |
| ALU separate from the CPU | It can be tested alone with thousands of cases |
| Shifts work bit by bit | The 8086 does the same and does not limit the count |
| Unknown opcodes raise an error | A silent NOP would hide missing features |

## Software requirements

MATLAB R2024b. No toolbox is needed. The reference data are stored in `tests/reference`, so neither FASM nor a C compiler is required.

## Installation and execution

```matlab
% from the repository root
runAllProjects(4, 3)      % project 04 of Level-3
runAllTests(4, 3)

% run one program and look at the trace (src on the path)
cpu = runProgram('examples/factorial.asm', true);
printTrace(cpu, 1:20)
```

| Example program | Shows |
|---|---|
| [`sum_array.asm`](examples/sum_array.asm) | Indexed addressing, LOOP, signed comparison |
| [`factorial.asm`](examples/factorial.asm) | Recursion, stack frame, MUL |
| [`wide_arithmetic.asm`](examples/wide_arithmetic.asm) | 32-bit ADD and SUB, BCD, division |
| [`bubble_sort.asm`](examples/bubble_sort.asm) | Nested loops, XCHG with memory |
| [`strings.asm`](examples/strings.asm) | SCASB, LODSB, STOSB, DOS output |
| [`keypad_display.asm`](examples/keypad_display.asm) | 8255, key scanning, XLATB |
| [`timer_interrupt.asm`](examples/timer_interrupt.asm) | 8253, 8259, interrupt service routine |

## Simulation figures

![Program trace](figures/01_program_trace.png)
![Stack and sort](figures/02_stack_and_sort.png)
![Flag regions](figures/03_flag_regions.png)
![Memory map and bus cycles](figures/04_memory_and_bus.png)
![Keypad and display](figures/05_keypad_display.png)
![Timer interrupt](figures/06_timer_interrupt.png)
![Serial frame](figures/07_serial_frame.png)

The bus cycles are drawn from the data-sheet sequence. They are not an output of the simulator.

## Numerical results

| Program | Result | Expected | Instructions |
|---|---|---|---|
| Array sum, largest | −363, 300 | −363, 300 | 39 |
| 8! | 40320 | 40320 | 98 |
| 12345678h + 00FFABCDh | 13340245h | 13340245h | – |
| 12345678h − 00FFABCDh | 1134AAABh | 1134AAABh | – |
| BCD 5839 + 2767 | 8606 | 8606 | – |
| 1000000 / 300 | 3333 remainder 100 | 3333 remainder 100 | – |
| Bubble sort, 10 bytes | sorted | sorted | 371 |
| Keys 0, 7, F, 9 | 0, 7, F, 9 shown | 0, 7, F, 9 | 202 |

- **Stack:** the recursion for 8! uses 48 bytes, that is 6 bytes for each of 8 calls (argument, return address, BP).
- **Timer:** the service routine starts every 100 clocks, exactly the reload value. The processor is halted for 88 % of the time.
- **Serial line:** all 256 bytes arrive correctly for clock errors from −5.25 % to +5.85 % (scan step 0.05 %).

Full output: [`results/microprocessor_results.txt`](results/microprocessor_results.txt).

## Result interpretation

- **CF and OF describe different errors.** Figure 3 shows that their regions overlap only partly. The same ADD serves signed and unsigned numbers, and the programmer chooses the flag.
- **Interrupts save work.** With polling, the processor would execute instructions all the time. With HLT and a timer interrupt it works only 12 % of the time in this example.
- **A word at an odd address costs two bus cycles**, because its bytes lie in different rows of the two memory banks. Data should therefore be aligned.
- **ROM must be at the top of the memory.** After reset the 8086 starts at FFFF0h. RAM must be at the bottom, because the interrupt vectors start at 00000h.

## Verification and validation

| Check | Reference | Result |
|---|---|---|
| Machine code of all examples and every instruction form | FASM 1.64 | 858 of 858 bytes equal |
| Results and flags of 28 ALU operations | 3000 cases recorded on a real x86 processor | All equal, with the exclusions below |
| Disassembled text assembled again | Original bytes | Equal |
| 16 conditional jumps, signed and unsigned | Direct comparison of the numbers | 96 of 96 |
| Programs | MATLAB arithmetic | Equal |
| Timer, interrupt controller, parallel port | Data-sheet behaviour | Pass |
| Automated tests | | 25 pass |

Excluded from the comparison are flags that Intel leaves undefined (for example OF after shifts by more than one). A few operands of AAA and AAS are also excluded, because the 80286 and later processors changed the carry into AH.

The recording program is [`x86_alu_reference.c`](tests/reference/x86_alu_reference.c).

## Limitations

- Only the listed subset runs. Typical DOS programs with BIOS calls do not work.
- Execution time cannot be read from the model. It counts instructions, not clock cycles.
- The peripherals implement the modes used in the course, not all modes of the chips.
- The behaviour that is special to the 8086 (PUSH SP, AAA, IDIV limit) follows the Intel documentation. I could not test it on a real 8086.

## What I learned

- Decoding is mostly bit fields. Once ModRM is understood, a few rules cover hundreds of instructions.
- Flags are easy to get nearly right. Only a large comparison with a real processor gives confidence.
- A subset must be stated clearly and must fail loudly outside its limits.
- An interrupt routine must save registers and send the end-of-interrupt command, or the system stops after the first event.

## Interview questions

**Why does the 8086 use segments?** Its registers have 16 bits, but the address bus has 20. A segment and an offset together reach 1 MB.

**What is the difference between JB and JL?** JB tests CF and is for unsigned numbers. JL tests SF ≠ OF and is for signed numbers.

**What happens in an interrupt?** FLAGS, CS and IP are pushed, IF and TF are cleared, and the new CS:IP is read from address 4n. IRET restores the three words.

**Why does the 8259 need an end-of-interrupt command?** Until then it regards the request as in service and blocks requests of equal or lower priority.

**Why is the keypad scanned row by row?** Sixteen keys then need only eight lines. One row is low at a time, so a low column identifies the key.

**Why can DIV cause an interrupt?** The quotient may not fit into AL or AX, or the divisor may be zero. The processor then calls interrupt 0.

## Future development

- Count clock cycles per instruction from the data sheet.
- Add far calls, LDS and LES.
- Add contact bounce to the keypad and debounce it in software.
- Connect the UART model to a complete 8251 register model.
