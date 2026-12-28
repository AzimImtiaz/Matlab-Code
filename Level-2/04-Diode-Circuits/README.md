# Project 04: Diode Circuits and a Zener-Regulated Supply

**Course:** EEE 235 – Electronic Circuits-I (Level-2)

## Project overview

This project analyses the standard diode circuits with a real exponential diode instead of an ideal switch: half-wave and bridge rectifiers, a reservoir capacitor, a Zener regulator, a clipper and a clamper. It then designs a complete 5 V, 40 mA supply that works with ±10 % mains variation.

Every waveform is checked against an LTspice simulation of the same circuits.

## Engineering problem statement

Hand formulas assume ideal diodes. With a 12 V transformer, two diode drops are 10 % of the voltage, so the formulas are visibly wrong. The designer also needs numbers that ideal theory does not give, such as peak diode current and switch-on surge.

## Objectives

- Solve a diode in series with a resistor exactly, without iteration problems.
- Compare rectifier output, efficiency and ripple with the ideal values.
- Test the ripple formula $I/(2fC)$ and find its error.
- Design a Zener regulator for the worst cases of input and load.
- Explain clipping and clamping with the same diode model.

## Relevant theory

**Diode.** Current grows exponentially with voltage: $i = I_s(e^{v/nV_T} - 1)$. Around 0.7 V, ten times more current needs only about 0.1 V more.

**Rectifiers.** A half-wave rectifier uses one half-cycle. A bridge uses both, but the current always passes through two diodes.

**Reservoir capacitor.** The capacitor charges near each voltage peak and supplies the load in between. Diodes conduct only for a short time, so their peak current is many times the load current.

**Zener regulator.** In breakdown, a Zener diode holds nearly constant voltage. The series resistor carries the difference between input and output. The Zener takes the current that the load does not use.

**Clipper and clamper.** A clipper removes the part of a waveform beyond a level. A clamper keeps the shape but moves it, because its capacitor charges to the peak.

## Mathematical derivations

**Diode and resistor.** For $m$ diodes and a resistance $R$ driven by $v$:

```math
v = iR + m\,nV_T\ln\left(1 + \frac{i}{I_s}\right)
```

Substituting $`w = (i + I_s)R/(m\,nV_T)`$ gives

```math
w + \ln w = \frac{v + I_sR}{m\,nV_T} + \ln\frac{I_sR}{m\,nV_T}
```

This is the Wright omega function, a form of Lambert's W. Solving the logarithmic form avoids overflow, since $e^{v/nV_T}$ is far too large to store when the drive voltage is high.

**Ideal rectifiers.** Averaging a rectified sine gives

```math
V_{dc} = \frac{V_m}{\pi}\ \text{(half)}, \quad \frac{2V_m}{\pi}\ \text{(bridge)}, \qquad
\eta = \frac{4}{\pi^2}, \quad \frac{8}{\pi^2}
```

**Ripple.** If the load discharged the capacitor for the full half-period, the ripple would be $V_r = I/(2fC)$. With an ideal diode, discharge ends when the rising sine meets the capacitor voltage, so

```math
V_r = \frac{I}{C\omega}\left[\pi - \cos^{-1}\left(1 - \frac{V_r}{V_m}\right)\right]
```

The hand formula is therefore always an overestimate, which is safe for design.

**Series resistor of the regulator.** The Zener must stay in breakdown at the lowest input and full load, and must not overheat at the highest input and no load:

```math
\frac{V_{max} - V_Z}{I_{Z,max}} \le R \le \frac{V_{min} - V_Z}{I_{L,max} + I_{Z,min}}
```

## Governing equations

The filter and the clamper each have one state, the capacitor voltage:

```math
C\frac{dv_C}{dt} = i_D\bigl(|v_s| - v_C\bigr) - i_L(v_C), \qquad
R_sC\frac{dv_C}{dt} = v_i - v_C - v_o
```

## Assumptions and parameter selection

| Quantity | Value | Reason |
|---|---|---|
| Secondary voltage | 12 V rms, 50 Hz, 0.5 Ω | Common small transformer |
| Diode | $I_s$ = 5 nA, $n$ = 1.8 | Gives 0.89 V at 1 A, typical of a 1 A silicon rectifier |
| Zener | 5.1 V at 49 mA, 7 Ω, 1 W | Nominal values of a 1N4733A |
| Reservoir capacitor | 470 µF | Ripple near 1 V at full load |
| Load | 0 to 40 mA | Small logic circuit |

- Temperature is constant at 27 °C. Junction capacitance and reverse recovery are neglected, which is reasonable at 50 Hz.
- The Zener is a voltage source and a resistance in breakdown. Its soft knee is not modelled, so a minimum current of 5 mA is kept.

## Methodology

1. `solveOmega` and `diodeCurrent` solve the diode equation.
2. `rectifier` and `clipper` need no time stepping, because they have no memory.
3. `simulateFilter` and `simulateClamper` integrate the capacitor voltage with `rungeKutta4`.
4. `designRegulator` picks the series resistor from the E12 values.
5. `zenerRegulator` calculates output voltage and Zener power.
6. `ltspice/diode_circuits.cir` contains the same circuits, and `ltspice/reference.csv` its results.

### Design decisions

| Decision | Reason |
|---|---|
| Exact solution instead of a fixed 0.7 V drop | Same accuracy as SPICE, and it still runs quickly |
| Fixed-step Runge-Kutta | The shortest time constant is 50 µs, so 10 µs steps are accurate and the method can be explained in full |
| Largest resistor that meets the limits | Less wasted power and less ripple at the output |
| LTspice results stored as a file | The tests run without LTspice installed |

## Software requirements

MATLAB R2024b, no toolboxes. LTspice is needed only to regenerate the reference file.

## Installation and execution

```matlab
% from the repository root
runAllProjects(4, 2)     % project 04 of Level-2
runAllTests(4, 2)
```

## Simulation graphs

![Rectifiers](figures/01_rectifiers.png)
![Reservoir capacitor](figures/02_reservoir_capacitor.png)
![Zener regulator](figures/03_zener_regulator.png)
![Clipper and clamper](figures/04_clipper_clamper.png)

## Numerical results

| Rectifier, 100 Ω load | DC output | Ideal | Efficiency | Ripple factor |
|---|---|---|---|---|
| Half-wave | 5.00 V | 5.40 V | 37.0 % | 1.237 |
| Bridge | 9.26 V | 10.80 V | 67.8 % | 0.545 |

| Capacitor, 50 mA load | Ripple | $I/(2fC)$ | Peak diode current | Switch-on surge |
|---|---|---|---|---|
| 100 µF | 3.70 V | 5.00 V | 0.34 A | 0.6 A |
| 470 µF | 0.88 V | 1.06 V | 0.50 A | 2.4 A |
| 2200 µF | 0.19 V | 0.23 V | 0.52 A | 8.4 A |

**Regulated supply, mains ±10 %**

| Quantity | Value |
|---|---|
| Capacitor voltage range | 12.8 V to 17.4 V |
| Allowed series resistor | 68 Ω to 178 Ω, chosen 150 Ω |
| Output, lowest input and full load | 4.86 V |
| Output, highest input and no load | 5.32 V |
| Largest Zener dissipation | 0.43 W of 1 W |
| Ripple reduction | 24 times |

Full output: [`results/diode_circuits_results.txt`](results/diode_circuits_results.txt).

## Verification and validation

| Check | Result |
|---|---|
| Largest difference from LTspice, all six outputs, 200 ms | 0.28 mV |
| Nearly ideal diode against $V_m/\pi$, $2V_m/\pi$, 40.5 %, 81.1 % | Within 0.2 % |
| Ripple with an ideal diode against the equation above | Within 1 % |
| Capacitor charge over one steady cycle | In equals out within 0.2 % |
| Regulator at its two resistor limits | Exactly 5 mA and exactly 1 W |
| Runge-Kutta error when the step is halved | Falls 16 times, as expected |
| Automated tests | 13 pass |

LTspice uses the same diode equation and parameters, so this checks the circuit solution. It does not check how well the parameters describe a particular diode.

## Limitations

- No temperature effects. A real supply needs a check when hot.
- The transformer is a voltage source with resistance. Leakage inductance would reduce the peak current.
- Output varies by 0.46 V over all conditions. That is acceptable for simple loads only.

## What I learned

- A larger capacitor reduces ripple but raises the switch-on surge: 2200 µF gives 8.4 A from a 50 mA supply.
- A Zener regulator wastes most power at no load, the opposite of a series regulator.
- MATLAB may run a toolbox function instead of mine if the names match. My first solver was 1000 times too slow for this reason.

## Interview questions

**Why is a bridge preferred to a half-wave rectifier?** Twice the DC output, ripple at 100 Hz instead of 50 Hz, so half the capacitor, and no DC current in the transformer. The cost is one more diode drop.

**Why are diode current peaks so high?** All the charge used in a half-cycle must be delivered during the short conduction time near the peak.

**What happens if the Zener regulator's load is disconnected?** The Zener carries all the current. This is its worst case, so its rating must be checked at no load and highest input.

**How would you improve the regulator?** Add an emitter follower, so that the Zener supplies only base current, or use a three-terminal regulator.

## Possible future improvements

- Add an emitter-follower stage.
- Add the effect of temperature on diode and Zener voltages.
- Compare with oscilloscope readings from the EEE 236 laboratory.
