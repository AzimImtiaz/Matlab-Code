# Project 08: Three-Phase AC System Analyzer

**Course:** EEE 121 – Electrical Circuits-II (Level-1)

## Project overview

This project analyses star and delta loads on a three-phase supply, both balanced and unbalanced. It calculates voltages, currents and power from phasors and shows what happens when the neutral wire is lost.

## Engineering problem statement

Most electrical energy is generated and distributed as three-phase AC. Engineers need to predict line currents, choose between star and delta, and understand the dangerous voltages that can appear on an unbalanced load without a neutral.

## Objectives

- Generate three-phase voltages and show line and phase relationships.
- Compare star and delta connections of the same impedance.
- Analyse unbalanced loads with and without a neutral.
- Confirm power by several independent methods.

## Relevant theory

| Balanced connection | Voltages | Currents |
|---|---|---|
| Star | $V_L = \sqrt3V_P$, leading by 30° | $I_L = I_P$ |
| Delta | $V_L = V_P$ | $I_L = \sqrt3I_P$, lagging by 30° |

In both cases $P = \sqrt3V_LI_L\cos\varphi$.

## Mathematical derivations

**Line voltage.** With $V_a = V\angle0°$ and $V_b = V\angle{-120°}$:

```math
V_{ab} = V_a - V_b = V\left(\frac32 + j\frac{\sqrt3}{2}\right) = \sqrt3\,V\angle30°
```

**Neutral displacement.** KCL at the star point of a load with admittances $Y = 1/Z$:

```math
V_n = \frac{V_aY_a + V_bY_b + V_cY_c}{Y_a + Y_b + Y_c + 1/Z_n}
```

With a perfect neutral ($Z_n = 0$) this is zero. Without a neutral, $1/Z_n = 0$.

**Star against delta.** Each delta impedance sees $\sqrt3$ times the voltage of a star impedance. Power depends on voltage squared, so delta takes three times the power.

**Two-wattmeter method.** Since $I_b = -I_a - I_c$ in a three-wire system, the total power reduces to $`P = \mathrm{Re}(V_{ab}I_a^*) + \mathrm{Re}(V_{cb}I_c^*)`$.

## Governing equations

```math
I_a = I_{ab} - I_{ca}, \qquad S = \sum V_{phase}I_{phase}^* = P + jQ
```

## Assumptions and parameter selection

- The source is balanced, 400 V line-to-line, 50 Hz, with sequence abc and no internal impedance.
- Lines have no impedance.
- $Z = 10 + j7.5$ Ω has magnitude 12.5 Ω and power factor 0.8, which gives round answers.
- The unbalanced load is 10 Ω, 20 Ω and $10 + j10$ Ω.

## Methodology

1. Build the source phasors and form line voltages by subtraction.
2. Solve star loads through the neutral displacement voltage.
3. Solve delta loads phase by phase, then use KCL at each corner.
4. Sum complex power and check it with the two-wattmeter method.
5. Rebuild the waveforms to find instantaneous power.

## Software requirements

MATLAB R2024b. No toolboxes are needed.

## Installation and execution

```matlab
% from the repository root
runAllProjects(8)
runAllTests(8)
```

## Simulation graphs

![Three-phase waveforms](figures/01_waveforms.png)
![Balanced phasors](figures/02_balanced_phasors.png)
![Star and delta](figures/03_star_vs_delta.png)
![Unbalanced load](figures/04_unbalanced_phasors.png)
![Instantaneous power](figures/05_instantaneous_power.png)

## Numerical results

| Balanced load | Star | Delta |
|---|---|---|
| Phase voltage | 230.94 V | 400 V |
| Phase current | 18.475 A | 32 A |
| Line current | 18.475 A | 55.426 A |
| Active power | 10.24 kW | 30.72 kW |

| Unbalanced star | With neutral | Without neutral |
|---|---|---|
| Voltage on phase a | 230.9 V | 146.1 V |
| Voltage on phase b | 230.9 V | **328.5 V** |
| Voltage on phase c | 230.9 V | 256.7 V |
| Neutral current | 22.31 A | 0 |
| Star-point voltage | 0 | 108.2 V |

Losing the neutral puts 328.5 V across a load rated for 231 V, which is 42 % too high.

Full output: [`results/three_phase_results.txt`](results/three_phase_results.txt).

## Verification and validation

| Check | Expected | Actual |
|---|---|---|
| $V_L/V_P$ | 1.732051 | 1.732051 |
| Balanced star power by hand | 10 240 W | 10 240.0000 W |
| Delta to star power | 3 | 3.000000 |
| Two-wattmeter method, unbalanced star | 10 823.5294 W | 10 823.5294 W |
| Balanced instantaneous power | constant | 10 240.0000 W throughout |
| Automated tests | 9 pass | 9 pass |

The tests also check that a small neutral impedance approaches the perfect-neutral result and a large one approaches the three-wire result.

## Limitations

- Source and line impedances are ignored.
- Only the load can be unbalanced, not the source.
- Harmonics are not included.

## What I learned

- A neutral wire keeps each phase voltage fixed when the load is unbalanced.
- Total power in a balanced system is constant, which gives motors a steady torque.
- Star-delta starting reduces a motor's line current to one third, for the same reason delta takes three times the power.

## Possible future improvements

- Add line impedance and voltage drop.
- Add unbalanced sources.
- Add three-phase power factor correction using Project 03.
