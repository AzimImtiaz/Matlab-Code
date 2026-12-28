# Project 03: AC Circuit and Power Factor Analyzer

**Course:** EEE 121 – Electrical Circuits-II (Level-1)

## Project overview

This project analyses sinusoidal steady-state circuits with complex numbers. It covers RMS values, impedance, phasors, active, reactive and apparent power, series and parallel resonance, and power factor correction.

## Engineering problem statement

An inductive load draws more current than its useful power requires, which increases losses in the supply. The task is to calculate the power flow in AC circuits, find their resonant behaviour, and size a capacitor that corrects a poor power factor.

## Objectives

- Solve series and parallel RLC circuits with complex impedance.
- Confirm phasor results against time-domain waveforms.
- Find resonant frequency, quality factor and bandwidth, by formula and from the curve.
- Correct a lagging load to a chosen power factor.

## Relevant theory

A sinusoid $v(t) = \sqrt2 V\cos(\omega t + \theta)$ is represented by the RMS phasor $V\angle\theta$. Differentiation becomes multiplication by $j\omega$, so differential equations become algebra. Current lags voltage in an inductor and leads it in a capacitor.

## Mathematical derivations

**RMS value.** For $v = V_m\cos\omega t$, the mean of $\cos^2$ over a period is ½, so $V_{rms} = V_m/\sqrt2$.

**Average power.** Multiplying the waveforms gives

```math
v\,i = VI\cos\varphi + VI\cos(2\omega t - \varphi)
```

The second term averages to zero, so $P = VI\cos\varphi$. Here $V$ and $I$ are RMS values and $\varphi$ is the angle by which current lags voltage.

**Half-power frequencies.** Series current falls to $1/\sqrt2$ of its peak when $|\omega L - 1/\omega C| = R$. Solving gives

```math
f_{1,2} = \mp\frac{BW}{2} + \sqrt{\left(\frac{BW}{2}\right)^2 + f_0^2}, \qquad BW = \frac{R}{2\pi L}
```

**Correction capacitor.** Active power is unchanged, so the capacitor supplies only the change in reactive power:

```math
Q_c = P(\tan\varphi_1 - \tan\varphi_2), \qquad C = \frac{Q_c}{2\pi f V^2}
```

## Governing equations

```math
Z_{series} = R + j\left(\omega L - \frac{1}{\omega C}\right), \qquad
Y_{parallel} = \frac1R + j\left(\omega C - \frac{1}{\omega L}\right)
```

```math
S = VI^* = P + jQ, \qquad pf = \frac{P}{|S|}, \qquad f_0 = \frac{1}{2\pi\sqrt{LC}}
```

| | Series | Parallel |
|---|---|---|
| Quality factor | $\omega_0L/R$ | $R/(\omega_0L)$ |
| At resonance | current is highest | impedance is highest |

## Assumptions and parameter selection

The circuits are linear, in steady state, and driven by one frequency. The main example uses a 230 V, 50 Hz supply. The resonance example uses $L$ = 10 mH and $C$ = 1 µF, which give $Q$ = 10 with $R$ = 10 Ω in series or 1 kΩ in parallel. Positive $Q$ means a lagging (inductive) load.

## Methodology

1. Calculate impedance, current and complex power.
2. Rebuild $v(t)$ and $i(t)$ and average their product as a check on $P$.
3. Sweep frequency and read the bandwidth from the curve, without using the formula.
4. Apply the same functions to the 64 kHz filters already in this repository.
5. Size the correction capacitor and recalculate the power factor from phasors.

## Software requirements

MATLAB R2024b. No toolboxes are needed.

## Installation and execution

```matlab
% from the repository root
runAllProjects(3)
runAllTests(3)
```

## Simulation graphs

![Waveforms and power](figures/01_waveforms_and_power.png)
![Phasor diagrams](figures/02_phasor_diagrams.png)
![Resonance](figures/03_resonance.png)
![Power factor](figures/04_power_factor.png)

## Numerical results

**Series RLC (30 Ω, 0.2 H, 100 µF):** $Z$ = 43.140 Ω ∠45.94°, $I$ = 5.3315 A, $P$ = 852.74 W, $Q$ = 881.19 var, power factor 0.6954 lagging. The inductor voltage is 335 V, which is more than the 230 V supply.

| Resonance | $f_0$ | $Q$ | $f_1$ | $f_2$ | Bandwidth |
|---|---|---|---|---|---|
| Formula | 1591.549 Hz | 10.000 | 1513.960 Hz | 1673.115 Hz | 159.155 Hz |
| Read from the curve | 1591.548 Hz | 10.000 | 1513.960 Hz | 1673.115 Hz | 159.155 Hz |

**Existing filters:** the [band-pass](../../RLC%20Band%20Pass%20Filter.m) design has a 401 Hz bandwidth and the [band-stop](../../RLC_Band_Stop_Filter.m) design 800 Hz. This check showed that the band-stop script's −3 dB markers had been drawn 400 Hz apart, and they have been corrected.

**Power factor correction, 2 kW load:**

| | Before | After 83.22 µF |
|---|---|---|
| Power factor | 0.70 lagging | 0.95 lagging |
| Supply current | 12.42 A | 9.15 A |

Current falls by 26.3 %, so loss in the supply line falls by 45.7 %.

Full output: [`results/ac_analyzer_results.txt`](results/ac_analyzer_results.txt).

## Verification and validation

| Check | Expected | Actual |
|---|---|---|
| $P$ from the average of $v(t)i(t)$ | 852.743 W | 852.743 W |
| Phasor sum of $V_R$, $V_L$, $V_C$ | 230 V | 230.000 V |
| Parallel current by KCL and by $V/Z$ | equal | both 3.1935 A |
| Power factor after correction | 0.95 | 0.9500 |
| Automated tests | 8 pass | 8 pass |

The tests include a 3-4-5 impedance triangle with a known answer, single-component limits and invalid inputs.

## Limitations

- Sinusoidal steady state only; harmonics and transients are not included.
- Inductors have no winding resistance and capacitors no losses.
- Capacitor sizing ignores standard component values and resonance with the supply.

## What I learned

- Voltages across $L$ and $C$ can each exceed the supply because they are in opposition.
- RMS magnitudes cannot simply be added; KVL and KCL need phasors.
- Too much correction capacitance makes the power factor leading and raises the current again.

## Possible future improvements

- Include the winding resistance of real inductors.
- Add locus diagrams of impedance and admittance.
- Extend the power calculation to non-sinusoidal currents using Project 06.
