# Project 01: Electrical Circuit Analysis Solver

**Course:** EEE 111 – Electrical Circuits-I (Level-1)

## Project overview

This project solves DC resistive circuits with matrices and checks every answer a second way. It covers Ohm's law, series and parallel networks, dividers, nodal and mesh analysis, superposition, Thevenin and Norton equivalents, and maximum power transfer.

## Engineering problem statement

Hand analysis works for two or three unknowns but becomes slow and error-prone beyond that. The task is to turn the hand methods into a general solver that accepts any resistive circuit with independent sources, and to show that its answers obey Kirchhoff's laws.

## Objectives

- Build the nodal and mesh matrix equations automatically from a circuit description.
- Confirm KCL, KVL and power balance numerically.
- Show that superposition and the Thevenin equivalent reproduce the full solution.
- Compare every main result with a hand calculation.

## Relevant theory

| Law or theorem | Statement |
|---|---|
| Ohm's law | $V = IR$ |
| KCL | The currents leaving a node add to zero (charge is conserved). |
| KVL | The voltage drops round a closed loop add to zero (energy is conserved). |
| Superposition | In a linear circuit, the response is the sum of the responses to each independent source alone. |
| Thevenin / Norton | Any linear two-terminal circuit behaves like $V_{th}$ in series with $R_{th}$, or $I_N$ in parallel with $R_{th}$. |

## Mathematical derivations

**Dividers.** The same current flows through series resistors, so $I = V_s/\sum R$ and

```math
V_k = V_s\frac{R_k}{\sum R}, \qquad I_k = I_s\frac{R_{eq}}{R_k}
```

The second result follows because parallel resistors share the voltage $I_s R_{eq}$.

**Nodal analysis.** KCL at node $a$, with a resistor $R$ to node $b$, contributes a leaving current $(V_a - V_b)/R$. Each resistor therefore adds $+1/R$ to the diagonal entries of $a$ and $b$, and $-1/R$ to the two off-diagonal entries.

A voltage source has no known current, so its current becomes an extra unknown and the equation $V_{from} - V_{to} = V_s$ is added. This does the same job as a supernode.

**Maximum power transfer.**

```math
P_L = \frac{V_{th}^2 R_L}{(R_{th}+R_L)^2}, \qquad
\frac{dP_L}{dR_L} = V_{th}^2\,\frac{R_{th}-R_L}{(R_{th}+R_L)^3} = 0
\;\Rightarrow\; R_L = R_{th},\quad P_{max} = \frac{V_{th}^2}{4R_{th}}
```

## Governing equations

- Nodal: $\mathbf{A}\mathbf{x} = \mathbf{z}$, where $\mathbf{x}$ holds node voltages and voltage-source currents.
- Mesh: $`\mathbf{R}\,\mathbf{I} = \mathbf{E}`$, with self resistances on the diagonal and minus the shared resistances off it.

## Assumptions and parameter selection

Resistors are ideal and linear, sources are ideal, wires have no resistance, and the circuit is in DC steady state.

```text
Circuit A                              Circuit B
 1 --R2 10-- 2 --R4 5-- 3               1 --R1 4-- 2 --R2 3-- 3
 |           |          |               |          |          |
50 V       R3 20      R5 15            12 V   RL 6 | 1 A (up) 6 V
 |           |          |               |          |          |
 0 ----------0----------0               0 ---------0----------0
```

Circuit A is the circuit in [`Circuit_Simulation_01.m`](../../Circuit_Simulation_01.m), written earlier in this repository. Circuit B has three sources and values that keep the hand solution short.

## Methodology

1. Describe the circuit as `{name, fromNode, toNode, value}` rows.
2. `solveNodal` builds and solves the matrix; `solveMesh` does the same for mesh currents.
3. `kclResidual` adds the element currents at each node, independently of the matrix.
4. `superposition` solves the circuit once per source.
5. `theveninEquivalent` solves three separate circuits for $V_{th}$, $R_{th}$ and $I_N$, so $V_{th} = I_N R_{th}$ is a real check.

## Software requirements

MATLAB R2024b was used. No toolboxes are needed. Any release from R2020a should have the required functions, but only R2024b has been tested.

## Installation and execution

```matlab
% from the repository root
runAllProjects(1)   % regenerates figures/ and results/
runAllTests(1)      % runs the tests
```

You can also open `src/main_circuit_analysis.m` and press Run. Keep the `Level-1/common` folder, which holds the plotting helpers.

## Simulation graphs

![Mesh and nodal analysis](figures/01_mesh_vs_nodal.png)
![Superposition](figures/02_superposition.png)
![Maximum power transfer](figures/03_maximum_power_transfer.png)
![Thevenin line](figures/04_thevenin_line.png)

## Numerical results

| Quantity | Computed | Hand calculation |
|---|---|---|
| Circuit A mesh currents | 2.5000 A, 1.2500 A | 2.5 A, 1.25 A |
| Circuit B node 2 | 8.0000 V | $(3+2+1)/0.75 = 8$ V |
| Superposition at node 2 | 4.0000 + 2.6667 + 1.3333 V | 4 + 8/3 + 4/3 V |
| $V_{th}$ | 10.2857 V | 72/7 V |
| $R_{th}$ | 1.7143 Ω | 4 ∥ 3 = 12/7 Ω |
| $I_N$ | 6.0000 A | 3 + 2 + 1 = 6 A |
| $P_{max}$ | 15.4286 W | $V_{th}^2/4R_{th}$ = 108/7 W |

Efficiency at maximum power is only 50 %, which is why power systems are not designed for maximum power transfer.

Full output: [`results/circuit_analysis_results.txt`](results/circuit_analysis_results.txt).

## Verification and validation

| Check | Expected | Actual |
|---|---|---|
| Largest KCL residual | 0 A | 1.6 × 10⁻¹⁵ A |
| Largest KVL residual | 0 V | 7.1 × 10⁻¹⁵ V |
| Sum of absorbed power | 0 W | 5.3 × 10⁻¹⁵ W |
| Mesh against nodal currents | equal | differ by 4.4 × 10⁻¹⁶ A |
| Automated tests | 12 pass | 12 pass |

The residuals are floating-point round-off. The tests also cover a short-circuited branch, floating nodes, conflicting voltage sources and invalid inputs.

## Limitations

- Independent sources only; dependent sources are not supported.
- DC resistive circuits only.
- `solveMesh` needs a planar circuit and does not handle current sources.

## What I learned

- Nodal and mesh analysis are two routes to the same linear system idea, and comparing them catches sign mistakes.
- With node voltages, KVL holds automatically, so the meaningful check is KCL. With mesh currents it is the other way round.
- A singular matrix has a physical meaning, such as a floating node.

## Possible future improvements

- Add dependent sources.
- Allow complex impedances so the same solver handles AC circuits.
- Read circuits from a text netlist.
