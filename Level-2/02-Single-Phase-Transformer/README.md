# Project 02: Single-Phase Transformer Analysis

**Course:** EEE 233 – Electrical Machines-I (Level-2)

## Project overview

This project finds the equivalent circuit of a 50 kVA, 2400:240 V transformer from its open-circuit and short-circuit tests. It uses that circuit to calculate voltage regulation and efficiency. A second, time-domain model with a saturating core calculates the inrush current when the transformer is switched on.

The steady-state results are checked against published textbook answers. The inrush waveform is checked against MathWorks' saturable transformer block.

## Engineering problem statement

Loading a 50 kVA transformer to measure its performance would need a 50 kVA load and waste energy. Two small tests give the same information. Steady-state circuits, however, cannot explain why an unloaded transformer sometimes trips its protection when it is switched on.

## Objectives

- Derive the equivalent circuit from the two tests, in ohms and per unit.
- Calculate regulation and efficiency at any load and power factor.
- Find where efficiency is highest and where regulation is zero.
- Measure the error of the usual textbook approximations.
- Simulate inrush current and explain its size, shape and harmonics.

## Relevant theory

**Principle.** An alternating voltage on one winding sets up an alternating flux in the core. The same flux links both windings, so each turn has the same induced voltage and $V_H/V_L = N_H/N_L = a$. The magnetising ampere-turns are small, so load currents are in the ratio $1/a$.

**Referring impedances.** Voltage scales by $a$ and current by $1/a$, so an impedance on the low-voltage side looks $a^2$ times larger from the high-voltage side.

**Losses.** Core loss (hysteresis and eddy currents) depends on flux, and so on voltage. It is nearly constant. Copper loss depends on the square of current.

**Per unit.** Dividing each impedance by $V_{rated}^2/S_{rated}$ gives values that are the same from both sides and similar for transformers of very different size.

## Mathematical derivations

**Open-circuit test.** The current is only a few percent of rated, so the series drop is neglected. With readings $V$, $I$, $P$:

```math
R_c = \frac{V^2}{P}, \qquad X_m = \frac{V^2}{\sqrt{(VI)^2 - P^2}}
```

**Short-circuit test.** The voltage is only 2 % of rated, so the shunt branch is neglected:

```math
R_{eq} = \frac{P}{I^2}, \qquad X_{eq} = \sqrt{\left(\frac{V}{I}\right)^2 - R_{eq}^2}
```

**Voltage regulation.** With all quantities referred to the high-voltage side and $V_2$ as reference:

```math
V_1 = V_2 + I_2\,(R_{eq} + jX_{eq}), \qquad
\text{regulation} = \frac{|V_1| - |V_2|}{|V_2|}
```

Setting $|V_1| = |V_2|$ gives the load angle for zero regulation, where $\theta$ is the angle of $Z_{eq}$ and $\varphi$ is positive for lagging current:

```math
\cos(\theta - \varphi) = -\frac{I_2 Z_{eq}}{2V_2}
```

This is possible only with a leading load. Regulation is highest near $\varphi = \theta$, when the voltage drop is in phase with $V_2$.

**Highest efficiency.** At load fraction $x$, efficiency is $xS\cos\varphi/(xS\cos\varphi + P_c + x^2P_{cu})$. Dividing by $x$ leaves $P_c/x + xP_{cu}$ to be minimised, which gives

```math
x^2P_{cu} = P_c \;\Rightarrow\; x = \sqrt{P_c/P_{cu}}
```

Efficiency is therefore highest where copper loss equals core loss, at any power factor.

**Inrush current.** Faraday's law makes flux the integral of voltage. If the switch closes at angle $\alpha$ after a voltage zero, with residual flux $\psi_r$ in the core, then in per unit

```math
\psi(t) = \psi_r + \cos\alpha - \cos(\omega t + \alpha), \qquad \psi_{max} = 1 + \cos\alpha + \psi_r
```

Closing at a voltage zero doubles the normal peak flux, before residual flux is added. The core saturates, and the current is then limited mainly by the small saturated inductance.

## Governing equations

The time-domain model uses the primary current $i$ and core flux $\psi$ as states, in per unit on peak values:

```math
\frac{L_1}{\omega}\frac{di}{dt} = v - R_1 i - e, \qquad
\frac{1}{\omega}\frac{d\psi}{dt} = e, \qquad
e = R_c\,\bigl(i - i_m(\psi)\bigr)
```

Here $i_m(\psi)$ is the magnetising curve: a steep line up to the knee and a shallow one beyond it.

## Assumptions and parameter selection

| Test | Side | Voltage | Current | Power |
|---|---|---|---|---|
| Open circuit | Low voltage | 240 V | 5.41 A | 186 W |
| Short circuit | High voltage | 48 V | 20.8 A | 617 W |

The readings are from Example 2.6 of A. E. Umans, *Electric Machinery*, 7th ed. (McGraw-Hill). They were chosen because the published answers allow an independent check.

- The two windings are assumed to share the series impedance equally, because the tests give only the sum.
- **The saturation data are assumed**, because the tests do not measure them: a knee at 1.2 pu flux, a saturated slope of 0.32 pu and up to 0.5 pu residual flux. The inrush results show typical behaviour, not a prediction for this particular transformer.
- The supply is ideal. A real supply impedance would reduce the inrush.
- Winding temperature is not corrected.

## Methodology

1. `equivalentCircuit` turns the readings into circuit parameters.
2. `loadPoint` solves the full T circuit and the approximate circuit side by side.
3. `optimumPoints` evaluates the closed-form optimum conditions.
4. `virtualTests` repeats both tests on the full circuit, to see whether the approximations were justified.
5. `simulateInrush` solves the saturating model, and `losslessInrushPeak` gives the hand estimate.
6. `buildReferenceModel` builds the same case with MathWorks' block.

### Design decisions

| Decision | Reason |
|---|---|
| Test each side at its easy level | Open circuit on the low-voltage side needs only 240 V; short circuit on the high-voltage side needs only 20.8 A |
| Compare exact and approximate circuits | Shows that the approximation is a choice with a known error |
| Flux as a state variable | Saturation depends on flux, and flux cannot jump, so residual flux is simply the initial condition |
| `ode15s` for inrush | The leakage inductance and core-loss resistance give a time constant below 1 µs beside a 60 Hz supply, which is a stiff problem |

## Software requirements

MATLAB R2024b. Simulink and Simscape Electrical are needed only for the cross-check, which is skipped if they are missing.

## Installation and execution

```matlab
% from the repository root
runAllProjects(2, 2)     % project 02 of Level-2
runAllTests(2, 2)
```

## Simulation graphs

![Voltage regulation](figures/01_regulation.png)
![Efficiency and losses](figures/02_efficiency.png)
![Inrush current](figures/03_inrush.png)
![Effect of closing angle](figures/04_closing_angle.png)
![Cross-check with MathWorks](figures/05_cross_check.png)
![Simulink model](figures/06_simulink_model.png)

## Numerical results

| Parameter (high-voltage side) | Ohms | Per unit |
|---|---|---|
| Series resistance | 1.426 | 0.0124 |
| Series reactance | 1.814 | 0.0157 |
| Core-loss resistance | 30 970 | 269 |
| Magnetising reactance | 4482 | 38.9 |

| Full load | Regulation |
|---|---|
| 0.8 lagging | 1.94 % |
| Unity | 1.25 % |
| 0.8 leading | 0.07 % |

Regulation is highest at 0.618 lagging and zero at 0.780 leading. With a more leading load, the secondary voltage rises above its no-load value.

**Efficiency.** 98.0 % at full load and 0.8 lagging. It is highest at 54.8 % load, where it reaches 98.7 % at unity power factor. Distribution transformers are often designed this way, because they run below full load most of the day.

**Inrush.** Closing at a voltage zero with 0.5 pu residual flux gives a 115 A peak, 3.9 times the rated peak. Closing at a voltage peak with no residual flux gives 0.77 A. In the first cycle the second harmonic is 28 % of the fundamental.

Full output: [`results/transformer_results.txt`](results/transformer_results.txt).

## Verification and validation

| Check | Expected | Actual |
|---|---|---|
| Series impedance | 1.42 + j1.82 Ω (Umans) | 1.426 + j1.814 Ω |
| Efficiency, full load, 0.8 lagging | 98.0 % (Umans) | 98.0 % |
| Regulation, 0.8 lagging | 1.92 % (Umans) | 1.94 % |
| Regulation, unity | 1.24 % (Umans) | 1.25 % |
| Tests repeated on the full circuit | 5.41 A, 186 W; 48 V, 617 W | 5.409 A, 186.1 W; 47.99 V, 616.9 W |
| Peak inrush | below 118 A (lossless limit) | 115 A |
| Inrush against the MathWorks block | near zero difference | 0.38 A (0.33 % of peak) |
| Automated tests | 15 pass | 15 pass |

The small regulation differences come from rounding in the textbook, which uses 2446 V and three-figure impedances. The tests also check power balance, energy balance during inrush, and full-load voltage and current against the MathWorks block.

The MathWorks comparison uses the same assumed core curve, so it checks the solution and not the saturation data.

## Limitations

- No hysteresis: residual flux is an input, not a result.
- The magnetising curve has two straight parts, so the harmonics of normal no-load current are not shown.
- One frequency only; core loss is not split into hysteresis and eddy-current parts.
- Parallel operation and three-phase connections are not covered.

## What I learned

- Two low-power tests are enough to predict full-load behaviour, and the approximations behind them cost less than 0.05 % here.
- A transformer can have zero or negative regulation, depending on the load power factor.
- Inrush depends on the instant of switching, not on the load, so the same transformer may trip on one attempt and not on the next.

## Interview questions

**Why is the open-circuit test done on the low-voltage side?** Core loss needs rated voltage. On the low-voltage side that is 240 V, which is safer and easier to supply than 2400 V.

**Why does the short-circuit wattmeter read copper loss?** Only 2 % of rated voltage is applied, so the flux is about 1 % of normal and core loss, which grows roughly with its square, is negligible.

**Why does protection measure the second harmonic?** Inrush flows in one winding only, so differential protection sees it as an internal fault. Inrush pulses are one-sided and contain a strong second harmonic, which fault current does not, so the relay uses it to block tripping.

**What happens if this 60 Hz transformer is used at 50 Hz at the same voltage?** Flux is proportional to $V/f$, so it rises by 20 %, to the assumed knee of the curve. Magnetising current and core heating increase. The voltage should be reduced to 50/60 of rated.

**Why is the rating in kVA and not kW?** Core loss depends on voltage and copper loss on current. Heating therefore depends on volt-amperes, whatever the power factor.

## Possible future improvements

- Add parallel operation and load sharing.
- Add hysteresis and calculate residual flux.
- Calculate all-day efficiency from a daily load curve.
- Compare with readings from the EEE 234 laboratory.
