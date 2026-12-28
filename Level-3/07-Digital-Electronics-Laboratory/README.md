# Project 07: Digital Electronics Laboratory

**Course:** EEE 351 – Digital Electronics (Level-3 Term-I)

## Project overview

This project is a small logic laboratory. It minimises Boolean functions, builds circuits from gates, simulates them with gate delays and designs synchronous circuits from state tables. Every circuit is compared with its complete truth table. The final application is a traffic light controller whose safety is checked for all states, not only for one simulation.

## Engineering problem statement

A logic circuit can have a correct truth table and still fail. Gates need time, so short false pulses appear, and a state machine can reach a combination nobody thought of. How can a circuit be designed from a description and shown to be correct in all cases?

## Learning objectives

- Convert numbers and calculate in two's complement and BCD.
- Minimise a function and know that the result is the smallest one.
- Explain carry delay, hazards and false decoder pulses.
- Design a synchronous circuit with D, T, JK or SR flip-flops.
- Prove a property of a state machine by checking all states.

## Engineering theory

**Two's complement.** The highest bit has a negative weight. Addition then works for signed numbers without extra hardware. Overflow occurs if the carry into the sign bit differs from the carry out of it.

**Minimisation.** Two product terms that differ in one variable can be combined. Terms that cannot be combined further are *prime implicants*. An *essential* prime implicant is the only one that covers some minterm.

**Hazard.** If an input change moves the output from one product term to another, both terms can be 0 for a moment. An additional term that covers both sides removes the pulse.

**Flip-flop.** The D flip-flop here consists of six NAND gates with feedback. It stores D at the rising clock edge only.

**Synchronous design.** The state table gives the next state. The excitation table of the flip-flop translates each change into input values. These are again Boolean functions and can be minimised. Unused states are don't-cares.

**Moore machine.** The outputs depend only on the state. They cannot change because of an input pulse.

## Mathematical derivations

**Carry look-ahead.** With $`G_i = A_iB_i`$ and $`P_i = A_i\oplus B_i`$ the carry is

```math
C_{i+1} = G_i + P_iC_i
```

Inserting this formula into itself gives every carry of a group directly from the group input:

```math
C_4 = G_3 + P_3G_2 + P_3P_2G_1 + P_3P_2P_1G_0 + P_3P_2P_1P_0C_0
```

The number of gate levels no longer grows with each bit, only with each group.

**Delay of the ripple adder.** Each stage adds one AND and one OR gate, so $`t = n(t_{AND}+t_{OR}) = 4n`$ ns.

**Hazard cover.** For $`F = AB + A'C`$ with $`B = C = 1`$, the output should be $`A + A' = 1`$. The inverter delay opens a gap. The consensus theorem $`AB + A'C = AB + A'C + BC`$ adds a term that stays at 1.

**JK excitation.** From $`Q^+ = JQ' + K'Q`$: for $`Q=0`$, $`J=Q^+`$ and K is free. For $`Q=1`$, $`K=(Q^+)'`$ and J is free.

**Worst-case waiting time.** Let $`W(s,a)`$ be the longest wait in state $`s`$ after $`a`$ seconds. The other road users act as an opponent:

```math
W(s,a) = 1 + \max_{other} W(\text{next}(s,a,other)), \qquad W(\text{goal}) = 0
```

The iteration ends when the values stop changing. If a loop without service existed, they would grow for ever.

## Governing equations

```math
V = C_n\oplus C_{n-1}, \qquad G_i = B_i\oplus B_{i+1}\ \text{(Gray code)}
```

```math
Q^+_{D} = D, \qquad Q^+_{T} = T\oplus Q, \qquad Q^+_{JK} = JQ'+K'Q, \qquad Q^+_{SR} = S+R'Q\ (SR=0)
```

## Variables and SI units

| Symbol | Meaning | Value or unit |
|---|---|---|
| $`A, B, \ldots`$ | Logic variables | 0 or 1 |
| $`t_{NOT}`$, $`t_{AND}`$, $`t_{XOR}`$ | Gate delays: inverter; AND, OR, NAND, NOR; XOR | 1, 2, 3 ns |
| $`n`$ | Word length | bits |
| D, M | Minimum and maximum time of a state is over | 0 or 1 |
| C, P | Car waits, pedestrian request | 0 or 1 |

## Assumptions and parameter selection

- The gate delays are my own round values in the range of fast logic families. They do not belong to one chip.
- Delays are equal for rising and falling edges and do not depend on the load.
- Traffic timing: main road at least 10 s green, side road 5 to 15 s, yellow 3 s, all red 1 s, walk 6 s, clearance 5 s.
- Car arrivals are random (one per 12 s), and one car per second leaves at green.

## System architecture

```mermaid
flowchart LR
  E["expression"] --> T["evaluateLogic<br/>truth table"] --> M["minimiseLogic<br/>exact cover"]
  S["state table"] --> D["designSequential<br/>excitation table"] --> M
  M --> N["coverNet, logicBlock<br/>gate network"]
  N --> V["evaluateNet<br/>all input combinations"]
  N --> G["simulateGates<br/>events and delays"]
  D --> Q["stepSequential<br/>gate equations"] --> L["traffic light"]
```

## Implementation methodology

1. `evaluateLogic` reads an expression with a recursive parser; no `eval` is used.
2. `minimiseLogic` finds all prime implicants and then the cheapest cover with branch and bound.
3. `logicBlock` returns circuits as lists of gates. `evaluateNet` calculates their truth table.
4. `simulateGates` keeps a list of future events and always processes the earliest one.
5. `designSequential` produces minimised flip-flop equations, and `stepSequential` runs these equations, not the table.
6. `trafficWorstCase` examines all states and ages of the controller.

| Design decision | Reason |
|---|---|
| Exact cover instead of a greedy choice | A greedy choice is not always minimal, for example in the cyclic map |
| Feedback in the gate simulator | Flip-flops can then be built from NAND gates |
| Eight states for the traffic light | Every 3-bit code is defined, so no unsafe unused state exists |

## Software requirements

MATLAB R2024b. No toolbox is needed.

## Installation and execution

```matlab
% from the repository root
runAllProjects(7, 3)      % project 07 of Level-3
runAllTests(7, 3)
```

## Simulation figures

![Karnaugh maps](figures/01_kmaps.png)
![Hazard](figures/02_hazard.png)
![Adders](figures/03_adders.png)
![Seven-segment decoder](figures/04_seven_segments.png)
![Flip-flop and counters](figures/05_flipflop_counters.png)
![Registers](figures/06_registers.png)
![Traffic light](figures/07_traffic_light.png)

## Numerical results

**Minimisation**

| Function | Result | Literals |
|---|---|---|
| Given expression, 9 minterms with 36 literals | B'D' + BD + A'BC | 7 |
| Prime numbers below 16 | A'B'C + B'CD + BC'D + A'BD | 12 |
| BCD digit, segment e | B'D' + CD' | 4 |
| Cyclic map, no essential term | A'B'C' + A'BD + AB'D' + ABC | 12 |

**Adders** (1…1 + 0 with incoming carry)

| Word length | Ripple carry | 4-bit look-ahead groups |
|---|---|---|
| 4 bits | 16 ns, 20 gates | 7 ns, 26 gates |
| 16 bits | 64 ns, 80 gates | 19 ns, 104 gates |
| 24 bits | 96 ns, 120 gates | 27 ns, 156 gates |

**Counters built from NAND gates**

| Counter | Settling time after the clock edge | Longest false decoder pulse |
|---|---|---|
| Ripple, 3 bits | 14.3 ns | 6.1 ns |
| Synchronous, 3 bits | 6.1 ns | 2.0 ns |

**Decade counter:** 18 literals with D, 9 with T and 11 with JK flip-flops. All unused states return to the count.

**Traffic light**

| Property | Result |
|---|---|
| Gate equations against the state table | Equal for all 128 combinations |
| States with two moving streams | 0 of 8 |
| Longest possible wait, first car on the side road | 29 s |
| Longest possible wait, pedestrian | 38 s |
| Simulated 2 h: mean wait of cars and pedestrians | 11.1 s and 12.0 s |

Full output: [`results/digital_electronics_results.txt`](results/digital_electronics_results.txt).

## Result interpretation

- **Look-ahead is worth its gates.** For 16 bits the adder is 3.4 times as fast with 30 % more gates.
- **The minimal circuit is not always the best circuit.** The smallest cover of $`AB + A'C`$ produces a 1 ns pulse. One additional term removes it.
- **A synchronous counter also has false decoder pulses.** Its NAND flip-flop needs 4 ns to rise and 6 ns to fall, so outputs do not change exactly together. The pulses are shorter than in the ripple counter, and the settling time does not grow with the number of bits. The decoder output must be sampled at the next clock edge or a Gray code must be used.
- **T and JK flip-flops suit counters** because counting is toggling. The D flip-flop needs more logic but only one input per bit.
- **The simulation did not find the worst case.** In two hours the longest pedestrian wait was 28 s, but 38 s is possible. Only the examination of all states gives this number.

## Verification and validation

| Check | Result |
|---|---|
| All 256 functions of three variables | Same truth table; smallest number of terms confirmed by brute force |
| 45 random functions with 4–6 variables and don't-cares | Correct |
| Multiplexers, decoder, encoder, comparator, adders | All input combinations correct |
| 16-bit look-ahead adder | 500 random sums correct |
| Number conversion | Equal to `dec2base` |
| Ripple delay | Equal to $`4n`$ ns |
| Gate-level flip-flop | Correct for random D that respects set-up and hold time |
| Counters modulo 6, 10, 13 with four flip-flop types | Correct |
| Sequence detector 1011 | Same positions as `strfind` for 400 random bits |
| Traffic light | Safety rules hold in all states and transitions |
| Automated tests | 23 pass |

**A fault found by a test.** The gate-level ripple counter first started at 6 and not at 0. The start values of the internal NAND nodes did not match a high clock input, so two flip-flops stored a 1 at time zero. Real circuits have the same problem at power-up. They need a reset input.

## Limitations

- The simulator does not detect set-up or hold violations. Metastability is not modelled.
- Fan-out, noise margins and logic families are not included.
- The minimiser guarantees the smallest two-level circuit. Multi-level circuits can be smaller. It is limited to 10 variables.
- The waiting bound holds for the first car in the queue and for time steps of 1 s, so up to 1 s must be added. The model has no sensor faults and no emergency vehicles. It is not a certified traffic controller.

## What I learned

- A truth table describes the final value, not the way to it.
- Exhaustive checks are possible for many digital circuits and are stronger than examples.
- Don't-cares reduce the circuit, but the unused states must then be examined.
- Safety rules should be written down first and tested for every state.

## Interview questions

**What is an essential prime implicant?** A prime implicant that covers a minterm which no other prime implicant covers. It must be part of every solution.

**Why does two's complement use one adder for addition and subtraction?** $`A - B = A + B' + 1`$. XOR gates invert B, and the carry input adds 1.

**What is the difference between a latch and a flip-flop?** A latch follows its input while the clock is high. A flip-flop takes the value only at the edge.

**Moore or Mealy?** Moore outputs depend only on the state and are free of input pulses. Mealy outputs react one clock earlier and often need fewer states.

**Why is there an all-red state?** It gives cars that entered at yellow time to leave the crossing before the other direction starts.

## Future development

- Add set-up and hold checks to the simulator.
- Generate Verilog from the equations and compare it on an FPGA.
- Extend the controller with a second pedestrian crossing.
