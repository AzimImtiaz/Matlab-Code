# Project 02: Power Electronics Converter Laboratory

**Course:** EEE 361 – Power Electronics (Level-3 Term-II)

## Project overview

This project models the main converter families of the course: five DC-DC converters, single- and three-phase controlled rectifiers, and square-wave and PWM inverters. Every circuit is solved switch by switch. Losses, ripple, harmonics and conduction modes follow from the waveforms and are compared with the textbook formulas.

The buck and boost converters are also built from Simscape Electrical blocks as an independent check.

## Engineering problem statement

- How far does a real converter deviate from the ideal formula, and where does the lost power go?
- When does the inductor current become discontinuous, and what does this do to the output voltage?
- How much do firing angle and modulation method affect the harmonics and the power factor?

## Learning objectives

- Compare diode, thyristor, MOSFET and IGBT by their conduction and switching losses.
- Derive gain and ripple of buck, boost, buck-boost, Cuk and SEPIC converters.
- Predict the output of controlled rectifiers with resistive and inductive loads.
- Calculate total harmonic distortion (THD), displacement factor and power factor.
- Compare inverter modulation methods at equal output voltage.

## Engineering theory

**Switching instead of dissipating.** A switch is either open (no current) or closed (little voltage), so it loses little power. Inductors and capacitors smooth the chopped waveform.

**Devices.** A MOSFET behaves like a resistor and switches fast. An IGBT has a nearly constant voltage drop but a slow current tail, so it is better at high current and low frequency. A thyristor turns off only when its current reaches zero. To turn on, its current must first exceed the latching level.

**Steady state.** Over one period, the average voltage of an inductor and the average current of a capacitor are zero. All ideal gain formulas follow from this.

**Discontinuous conduction.** At light load the inductor current reaches zero before the period ends. The diode opens, and the output voltage then depends on the load and no longer only on the duty cycle.

**Rectifier harmonics.** A bridge draws current in blocks. Only the fundamental of this current carries active power; the rest loads the supply without doing work.

## Mathematical derivations

**Gain by volt-second balance.** For the boost converter, $`V_{in}DT + (V_{in}-V_o)(1-D)T = 0`$.

| Converter | $`V_o/V_{in}`$ | Inductor ripple | Capacitor ripple |
|---|---|---|---|
| Buck | $`D`$ | $`(V_{in}-V_o)DT/L`$ | $`\Delta i\,T/(8C)`$ |
| Boost | $`1/(1-D)`$ | $`V_{in}DT/L`$ | $`I_oDT/C`$ |
| Buck-boost, SEPIC | $`D/(1-D)`$ | $`V_{in}DT/L`$ | $`I_oDT/C`$ |
| Cuk | $`D/(1-D)`$ | $`V_{in}DT/L`$ | $`\Delta i_2\,T/(8C)`$ |

**Exact periodic solution.** In each switch state the circuit is linear, $`\dot x = A_kx + B_ku`$, with the solution $`x(t) = e^{A_kt}x_0 + \int e^{A_k\tau}B_ku\,d\tau`$. Chaining the intervals of one period gives $`x(T) = Px(0) + q`$. In steady state $`x(T) = x(0)`$, so

```math
x(0) = (I - P)^{-1}q
```

This gives the steady state directly, without simulating the start-up. In discontinuous mode the time at which the diode stops is found together with it.

**Critical inductance.** The mode changes when the mean inductor current equals half the ripple. For the buck converter, $`L_{crit} = (1-D)R/(2f)`$.

**Rectifiers with continuous current**

| Bridge | $`V_{d0}`$ | Fully controlled | Half controlled |
|---|---|---|---|
| Single-phase | $`2\sqrt2\,V/\pi`$ | $`V_{d0}\cos\alpha`$ | $`V_{d0}(1+\cos\alpha)/2`$ |
| Three-phase | $`3\sqrt2\,V/\pi`$ | $`V_{d0}\cos\alpha`$ | $`V_{d0}(1+\cos\alpha)/2`$ |

**Inverters.** The amplitude of the fundamental is $`4V_{dc}/\pi`$ for a square wave, $`mV_{dc}`$ for single-phase PWM, and $`mV_{dc}/2`$ per phase for three-phase PWM.

## Governing equations

```math
\mathrm{THD} = \frac{\sqrt{\sum_{n\ge2} I_n^2}}{I_1}, \qquad \mathrm{PF} = \frac{P}{V_{rms}I_{rms}}, \qquad P_{sw} = \tfrac12 V_{off}\,(I_{on}t_r + I_{off}t_f)\,f_{sw}
```

## Variables and SI units

| Symbol | Meaning | Value |
|---|---|---|
| $`V_{in}`$, $`f_{sw}`$ | Input voltage, switching frequency | 24 V, 100 kHz |
| $`L`$, $`C`$, $`C_1`$ | Inductor(s), output and coupling capacitor | 100 µH, 100 µF, 22 µF |
| $`R`$ | Load | 10 Ω |
| $`r_L`$, $`R_{on}`$ | Inductor and MOSFET resistance | 50 mΩ, 30 mΩ |
| $`V_d`$, $`r_d`$ | Diode threshold, slope resistance | 0.5 V, 20 mΩ |
| $`t_r`$, $`t_f`$ | Switching times | 30 ns, 30 ns |
| $`\alpha`$, $`D`$, $`m`$, $`m_f`$ | Firing angle (°), duty cycle, modulation index, frequency ratio | varied |

## Assumptions and parameter selection

- All component values are assumed typical values and not those of a specific product.
- Conduction losses are part of the circuit equations. Switching losses are added afterwards with a linear overlap of voltage and current, so they do not affect the waveforms.
- Diode reverse recovery, gate losses and core losses are ignored.
- Rectifier devices are ideal and the supply has no inductance, so commutation is instantaneous.
- Inverter switches are ideal, without dead time. The DC voltage is constant.

## System architecture

```mermaid
flowchart LR
  S[converterSpec] --> M["converterModel<br/>A, B for each switch state"]
  M --> P["steadyConverter<br/>exact periodic state, CCM or DCM"]
  M --> T["simulateStartup"]
  S --> X["buildSwitchedModel<br/>Simscape Electrical"]
  T --> V{compare}
  X --> V
  R["rectifier"] --> H["harmonics, totalDistortion"]
  I["inverter"] --> H
```

## Implementation methodology

1. `converterModel` holds the state equations of the five converters. `steadyConverter` solves any of them.
2. `idealRipple` contains the textbook formulas for comparison.
3. `rectifier` treats a single-phase bridge as a two-phase one. The same rule for the upper and lower device group then covers both bridges, and freewheeling follows by itself when both devices belong to the same phase.
4. `inverter` compares sine and triangle and solves the R-L load exactly for one period.
5. `drawCircuit` draws the schematics from lists of components.

## Software requirements

MATLAB R2024b. Simulink with Simscape Electrical (Specialized Power Systems) is needed only for the cross-check, which is skipped if missing.

## Installation and execution

```matlab
% from the repository root
runAllProjects(2, 3)      % project 02 of Level-3
runAllTests(2, 3)
```

## Simulation figures

![Devices](figures/01_devices.png)
![Circuits](figures/02_dc_dc_circuits.png)
![Waveforms](figures/03_dc_dc_waveforms.png)
![Gain, efficiency and modes](figures/04_gain_efficiency_modes.png)
![Simscape check](figures/05_simscape_check.png)
![Rectifier waveforms](figures/06_rectifier_waveforms.png)
![Rectifier control](figures/07_rectifier_control.png)
![Inverters](figures/08_inverters.png)
![Inverter control](figures/09_inverter_control.png)
![Simulink buck model](figures/10_simulink_buck.png)
![Simulink boost model](figures/11_simulink_boost.png)

## Numerical results

**DC-DC converters** at $`D`$ = 0.4:

| Converter | $`V_o`$ ideal | $`V_o`$ real | Current ripple | Voltage ripple | Efficiency |
|---|---|---|---|---|---|
| Buck | 9.60 V | 9.23 V | 0.59 A | 7.3 mV | 95.4 % |
| Boost | 40.00 V | 38.70 V | 0.94 A | 155 mV | 96.3 % |
| Buck-boost | 16.00 V | 15.19 V | 0.95 A | 60.7 mV | 93.7 % |
| Cuk | 16.00 V | 15.28 V | 0.96 A | 11.9 mV | 94.3 % |
| SEPIC | 16.00 V | 15.28 V | 0.96 A | 61.1 mV | 94.3 % |

**Rectifiers** with 10 Ω and 100 mH:

| Bridge | $`\alpha`$ | Mean voltage | Supply current THD | Power factor |
|---|---|---|---|---|
| Single-phase, full | 60° | 103.5 V | 18.3 % | 0.467 |
| Single-phase, half | 60° | 155.3 V | 27.8 % | 0.799 |
| Three-phase, full | 0° | 540.2 V | 29.7 % | 0.955 |
| Three-phase, full | 60° | 270.1 V | 29.6 % | 0.478 |
| Three-phase, half | 60° | 405.1 V | 65.7 % | 0.717 |

**Inverters** from 400 V DC, 10 Ω and 20 mH, $`m`$ = 0.8, $`m_f`$ = 21:

| Inverter | Fundamental (RMS) | Voltage THD | Current THD |
|---|---|---|---|
| Square wave | 360.1 V | 48.1 % | 20.4 % |
| PWM, bipolar | 226.3 V | 141.3 % | 10.3 % |
| PWM, unipolar | 226.2 V | 72.4 % | 2.8 % |
| Three-phase six-step | 180.1 V | 30.8 % | 8.4 % |
| Three-phase PWM | 113.1 V | 86.9 % | 4.5 % |

Full output: [`results/power_electronics_results.txt`](results/power_electronics_results.txt).

## Result interpretation

- **The boost gain has a maximum.** The ideal formula goes to infinity as $`D \to 1`$. With 50 mΩ in the inductor, the gain peaks at 5.6 near $`D`$ = 0.90 and then falls, because the switch is closed so long that the inductor current mostly heats its own resistance.
- **Light load raises the buck voltage.** At 100 Ω the converter is discontinuous and gives 13.8 V instead of 9.6 V. Without feedback, the duty cycle alone does not set the voltage.
- **The Cuk output ripple is a fifth of the SEPIC ripple.** Its output is fed through an inductor, the SEPIC output through a diode that conducts only part of the time.
- **PWM has the higher voltage THD but the lower current THD.** It moves the harmonics to high frequencies, where the load inductance blocks them. With a purely resistive load (0 mH), the current THD is the full 141 %.
- **Unipolar PWM equals doubling the carrier frequency.** The harmonics around $`m_f`$ cancel between the two legs, and the first ones appear around $`2m_f`$.
- **A half-controlled bridge improves the power factor** at reduced voltage because the load current freewheels past the supply. The price is more distortion and no operation as an inverter.

## Verification and validation

| Check | Result |
|---|---|
| Ideal gain of all five converters at three duty cycles | Within 0.2 % |
| Ripple formulas | Within 3 % |
| Input power = output + all losses | Within 10⁻⁴ |
| Critical inductance ± 3 % | Changes the mode as predicted |
| Discontinuous gains against closed forms | Within 0.1 % |
| Start-up against Simscape Electrical, 3 ms | 18 mV (buck, 16.3 V peak), 2 mV (boost, 63.4 V peak) |
| Six-pulse supply harmonics $`1/n`$ at $`n`$ = 5, 7, 11, 13 | Within 0.002 |
| PWM carrier harmonics against Bessel functions | Within 1 % |
| Automated tests | 20 pass |

The converters have not been built or measured.

## Limitations

- Discontinuous mode is not modelled for the Cuk and SEPIC converters. The program reports an error instead of a wrong result.
- Switching loss is an estimate. Real values depend on layout, gate drive and reverse recovery.
- Source inductance causes commutation overlap in real rectifiers and lowers their voltage.
- The converters run with a fixed duty cycle. Voltage control is not part of this project.

## What I learned

- Linear circuit theory still works for switching circuits if it is applied piece by piece.
- Small resistances decide what a boost converter can do at high duty cycle.
- THD of voltage and current are different questions. The load decides which harmonics matter.
- Checking input power against output plus losses finds modelling errors quickly.

## Interview questions

**MOSFET or IGBT?** For the assumed 600 V devices the conduction voltages are equal at 12 A. Above that the IGBT conducts better. At 20 A the MOSFET still wins above 6.2 kHz because it switches faster.

**Why does a boost converter need a load?** Each period transfers energy to the output. Without a load, the capacitor voltage rises until something breaks.

**Why must a thyristor gate pulse be long with an inductive load?** The current rises slowly. If the pulse ends before the latching current is reached (154 µs here), the thyristor turns off again.

**When does a fully controlled bridge return power to the supply?** For firing angles above 90°, if the load provides a DC source that keeps the current flowing. A passive load cannot do this, so its mean voltage only falls to zero.

**Why is an odd multiple of three often chosen for $`m_f`$ in three-phase PWM?** The carrier harmonic is then the same in all phases and cancels in the line voltages.

## Future development

- Add voltage-mode and current-mode control with a small-signal model.
- Include source inductance and commutation overlap in the rectifiers.
- Add AC-AC converters: phase control and a cycloconverter.
