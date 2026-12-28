# Project 10: Op-Amp and Active Filter Design

**Course:** EEE 245 – Electronics II (Level-2)

## Project overview

This project designs an anti-aliasing filter from a specification down to components that can be bought. It compares a Butterworth and a Chebyshev design, includes the limits of real op-amps, checks the circuits in LTspice, and predicts how many units would pass a production test.

## Engineering problem statement

A speech signal up to 3.4 kHz is sampled at 13.4 kHz. Everything above 10 kHz would fold back into the speech band and could not be removed later. An analogue filter must remove it before sampling. The ideal formulas give a filter with exact components and perfect amplifiers. Neither exists.

**Specification:** gain within ±1 dB up to 3.4 kHz, at least 40 dB attenuation from 10 kHz.

## Objectives

- Show what gain-bandwidth product and slew rate limit.
- Calculate the lowest order for both filter types.
- Turn poles into resistors and capacitors from standard series.
- Compare the filters in time as well as in frequency.
- Find what a real op-amp changes, and verify it in LTspice.
- Estimate the production yield for different capacitor tolerances.

## Relevant theory

**Gain-bandwidth product.** The open-loop gain of a compensated op-amp falls by 20 dB per decade. Feedback exchanges gain for bandwidth, so their product is constant.

**Slew rate.** The input stage can deliver only a limited current to the compensation capacitor. The output therefore cannot change faster than SR. This is a limit for large signals and has nothing to do with bandwidth.

**Butterworth and Chebyshev.** Butterworth is as flat as possible at zero frequency. Chebyshev allows a ripple in the passband and falls faster after it. For the same specification it needs a lower order.

**Q of a section.** Every pair of poles has a natural frequency and a quality factor. High Q means a peak, and high sensitivity to component errors.

## Mathematical derivations

**Full-power bandwidth.** The largest slope of $V_p\sin\omega t$ is $\omega V_p$, so

```math
f_{FP} = \frac{SR}{2\pi V_p}
```

Far above this frequency the output is a triangle with peak $SR/(4f)$.

**Order.** With $k^2 = (10^{A_s/10}-1)/(10^{A_p/10}-1)$:

```math
n_{Butterworth} \ge \frac{\ln k}{\ln(f_s/f_p)}, \qquad n_{Chebyshev} \ge \frac{\cosh^{-1}k}{\cosh^{-1}(f_s/f_p)}
```

**Sallen-Key section with unity gain.** Kirchhoff's current law at the two nodes gives

```math
H(s) = \frac{1}{1 + sC_2(R_1+R_2) + s^2R_1R_2C_1C_2}
```

Comparing with $1 + s/(\omega_0Q) + s^2/\omega_0^2$, the resistors are the roots of a quadratic equation:

```math
R_{1,2} = \frac{1 \pm \sqrt{1 - 4Q^2C_2/C_1}}{2Q\omega_0C_2}
```

They are real only if $C_1 \ge 4Q^2C_2$. This is why a section with high Q needs very different capacitors.

**Stopband of a real section.** At high frequency the op-amp has no gain left. The signal passes through $R_1$ and $C_1$ directly to the output and drops only across the output resistance $R_o$. The gain of a section then stops at about $R_o/R_1$ instead of falling to zero.

## Governing equations

```math
A(f) = \frac{A_0}{1 + jfA_0/GBW}, \qquad \frac{dv_o}{dt} = SR\,\tanh\frac{2\pi\,GBW\,(v_{in}-v_o)}{SR}
```

## Assumptions and parameter selection

| Quantity | 741 | TL07x |
|---|---|---|
| Open-loop gain | $2\times10^5$ | $2\times10^5$ |
| Gain-bandwidth product | 1 MHz | 3 MHz |
| Slew rate | 0.5 V/µs | 13 V/µs |
| Output resistance | 75 Ω | 125 Ω |

These are typical values and not guaranteed limits.

- Design ripple 0.5 dB. This leaves 0.5 dB for component errors.
- Smallest capacitor 1 nF, much larger than stray capacitance.
- Resistors from the E96 series, capacitors from the E12 series.
- Component errors are uniformly distributed inside the tolerance.

## Methodology

1. `opAmp`, `closedLoopGain` and `follower` model the amplifier.
2. `filterSpec`, `filterOrder` and `filterSections` calculate order and poles.
3. `designStages` and `preferredValue` choose components.
4. `idealResponse` and `realResponse` calculate the gain without and with op-amp limits.
5. `stepAndDelay` calculates step response and group delay.
6. `toleranceYield` simulates 2000 random units.
7. `writeNetlist` writes the LTspice file from the same component values.

### Design decisions

| Decision | Reason |
|---|---|
| Unity gain in every section | Full bandwidth of the op-amp, and no gain resistors that add error |
| Capacitors first, then resistors | Resistors exist in much finer steps |
| Section with low Q first | The peak of the high-Q section then acts on a signal that is already filtered |
| Butterworth corner placed between both limits | Passband and stopband share the spare margin |
| Whole cascade solved by nodal analysis | It includes loading between sections, and can be compared with LTspice directly |
| Rows of the matrix scaled before solving | Entries differ by ten orders of magnitude; without scaling, rounding errors became visible at very high gain |

## Software requirements

MATLAB R2024b, no toolboxes. LTspice is needed only to repeat the reference simulations in [`ltspice/`](ltspice).

## Installation and execution

```matlab
% from the repository root
runAllProjects(10, 2)     % project 10 of Level-2
runAllTests(10, 2)
```

## Simulation graphs

![Op-amp limits](figures/01_op_amp_limits.png)
![Filter design](figures/02_filter_design.png)
![Time domain](figures/03_time_domain.png)
![Real op-amps](figures/04_real_op_amps.png)
![Tolerance](figures/05_tolerance.png)

## Numerical results

**Op-amp limits.** The 741 has a bandwidth of 1 MHz as a follower, but it can deliver a 10 V sine wave only up to 8.0 kHz. At 20 kHz the output is a triangle with a peak of 6.2 V. The TL07x reaches 207 kHz.

**Design**

| | Butterworth | Chebyshev |
|---|---|---|
| Order | 6 | 4 |
| Op-amps | 3 | 2 |
| Highest Q | 1.93 | 2.94 |
| Passband with standard values | −0.26 to 0 dB | −0.10 to 0.47 dB |
| Gain at 10 kHz | −43.7 dB | −44.8 dB |

**Component values**

| Filter | Section | $R_1$ | $R_2$ | $C_1$ | $C_2$ |
|---|---|---|---|---|---|
| Butterworth | 1 | 47.5 kΩ | 23.7 kΩ | 1.2 nF | 1 nF |
| | 2 | 34.0 kΩ | 18.2 kΩ | 2.2 nF | 1 nF |
| | 3 | 10.2 kΩ | 8.87 kΩ | 15 nF | 1 nF |
| Chebyshev | 1 | 73.2 kΩ | 38.3 kΩ | 2.2 nF | 1 nF |
| | 2 | 10.2 kΩ | 5.11 kΩ | 39 nF | 1 nF |

**Real op-amps.** Even the 741 changes the gain at 3.4 kHz by only about 0.1 dB. The stopband is different: above about 200 kHz the attenuation becomes smaller again. For the Chebyshev filter with the TL07x it is only 95 dB at 10 MHz. The faster op-amp is worse there because its output resistance is higher.

**Yield with 1 % resistors**

| Capacitors | Butterworth | Chebyshev |
|---|---|---|
| 10 % | 80.7 % | 51.2 % |
| 5 % | 98.9 % | 87.2 % |
| 2 % | 100 % | 100 % |

**Choice.** With 2 % capacitors, the Chebyshev filter saves one op-amp and four passive parts. With 5 % capacitors, one unit in eight would fail, so the Butterworth filter is the better product.

Full output: [`results/active_filters_results.txt`](results/active_filters_results.txt).

## Verification and validation

| Check | Result |
|---|---|
| Butterworth Q values of order 4 and 5 against standard tables | Agree to 4 digits |
| Chebyshev gain against the Chebyshev polynomial, orders 3, 4 and 7 | $10^{-8}$ relative |
| One order lower | Does not meet the specification |
| All four real circuits against LTspice, 100 Hz to 10 MHz | Within 0.00001 dB |
| Slew-limited output against LTspice | Within 1 mV of 10 V |
| Group delay against the numerical slope of the phase | $10^{-5}$ relative |
| Automated tests | 12 pass |

LTspice uses the same one-pole op-amp model. The comparison checks my circuit equations, not the behaviour of a real 741.

## Limitations

- Noise, offset, input capacitance and supply limits are not included.
- Real op-amps have more than one pole, and their output resistance changes with frequency. The result above 1 MHz shows the trend only.
- The yield assumes independent errors. Capacitors from one batch usually have similar errors, which shifts the corner frequency but keeps the shape.

## What I learned

- The nominal response says little about a product. The yield decided between the two filters.
- Bandwidth and slew rate are different limits, and for large signals the slew rate usually comes first.
- An active filter does not block high-frequency interference. A simple RC filter in front of it does.

## Interview questions

**Why not one section of sixth order?** The position of each pole would depend on every component. Separate sections keep the errors separate.

**Why does the Chebyshev filter have a lower yield?** Its Q is higher, and its ripple already uses half of the allowed error.

**The filter works at 100 mV but distorts at 10 V. What is wrong?** The slew rate is too low. Distortion that depends on amplitude is not a bandwidth problem.

**What does group delay mean here?** The delay of the Chebyshev filter changes from about 130 µs to 310 µs in the passband. For speech this is not important. For pulses it changes the shape.

**Why is $C_1$ so large in the last section?** The condition $C_1 \ge 4Q^2C_2$ requires at least 34.6 nF for Q = 2.94.

## Possible future improvements

- Add a noise calculation.
- Compare with the multiple-feedback circuit, whose stopband is better.
- Add a Bessel design with constant delay.
