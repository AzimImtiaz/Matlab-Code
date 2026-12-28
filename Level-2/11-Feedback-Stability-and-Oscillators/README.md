# Project 11: Feedback Amplifier Stability and Oscillators

**Course:** EEE 245 – Electronics II (Level-2)

## Project overview

Feedback makes amplifiers accurate, but too much phase shift turns them into oscillators. This project studies both sides. The first part finds when an amplifier becomes unstable and compares ways to prevent it. The second part designs a Wien-bridge oscillator, where the instability is wanted and must be controlled.

## Engineering problem statement

- An amplifier with 100 dB of gain oscillates when it is used as a follower. How can it be made stable without losing all its bandwidth?
- A stable op-amp starts to ring when it drives a long cable. Why, and what is the simplest cure?
- An oscillator must start by itself, but must also stop growing. What sets its amplitude, its distortion and its frequency?

## Objectives

- Calculate phase margin, gain margin and closed-loop poles.
- Compare three compensation methods at equal phase margin.
- Size the isolation resistor for a capacitive load.
- Predict amplitude and distortion of an oscillator, and check them in LTspice.
- Show how the op-amp shifts the frequency.

## Relevant theory

**Loop gain.** With amplifier $A$ and feedback factor $\beta$, the closed-loop gain is $A/(1+T)$ with $T = A\beta$. If $T$ reaches $-1$, the output is finite without an input. The circuit oscillates.

**Margins.** The phase margin is the distance to $-180^\circ$ where $|T| = 1$. The gain margin is the distance to $|T| = 1$ where the phase is $-180^\circ$.

**Compensation.** The loop gain must fall to 1 before the phase shift becomes too large. This costs bandwidth. The methods differ in how much.

**Barkhausen condition.** An oscillator needs $T = 1$ exactly at one frequency. In practice the gain is made slightly larger, and a nonlinear element reduces it as the amplitude grows.

## Mathematical derivations

**Largest stable loop gain with three poles.** The characteristic equation $(1+s\tau_1)(1+s\tau_2)(1+s\tau_3) + T_0 = 0$ and the Routh criterion give

```math
T_{0,max} = (\tau_1+\tau_2+\tau_3)\left(\frac1{\tau_1}+\frac1{\tau_2}+\frac1{\tau_3}\right) - 1
```

Only the ratios of the poles matter.

**Miller compensation.** The node equations of a gain stage with a capacitor $C_f$ from output to input give the denominator

```math
1 + s\left[R_1(C_1+C_f) + R_2(C_2+C_f) + g_mR_1R_2C_f\right] + s^2R_1R_2\left[C_1C_2 + C_f(C_1+C_2)\right]
```

For large $C_f$ the poles are approximately

```math
f_{p1} \approx \frac{1}{2\pi g_mR_1R_2C_f}, \qquad f_{p2} \approx \frac{g_mC_f}{2\pi[C_1C_2 + C_f(C_1+C_2)]}
```

The first pole falls and the second pole **rises**. A zero in the right half plane appears at $g_m/(2\pi C_f)$.

**Capacitive load.** The output resistance and the load add a pole at $1/(2\pi R_oC_L)$ inside the loop. A resistor $R_{iso}$ between output and load moves this pole to $1/(2\pi(R_o+R_{iso})C_L)$ and adds a zero at $1/(2\pi R_{iso}C_L)$, which gives phase back.

**Wien network.** With $x = \omega RC$:

```math
\beta = \frac{jx}{1 - x^2 + 3jx}
```

At $x = 1$ it is real and equals 1/3, so the amplifier needs a gain of 3.

**Amplitude.** Two diodes reduce the feedback resistance as the signal grows. For a sine wave of amplitude $a$ at the input, the fundamental of the output must be exactly $3a$. This is the describing function method:

```math
1 + \frac{R_{f1}}{R_g} + \frac{U_1(a)}{a} = 3
```

where $U_1$ is the fundamental of the voltage across the diode network.

**Real op-amp.** With a gain-bandwidth product GBW and $g = f_0/GBW$, the frequency becomes

```math
f = \frac{f_0}{\sqrt{1 + 3Kg}} \approx f_0\left(1 - 4.5\,\frac{f_0}{GBW}\right)
```

## Governing equations

Oscillator with $v_1$ on the series capacitor and $v_2$ at the input:

```math
RC\frac{dv_1}{dt} = v_o - v_1 - v_2, \qquad RC\frac{dv_2}{dt} = v_o - v_1 - 2v_2
```

```math
v_o = v_2 + \frac{v_2}{R_g}R_{f1} + u, \qquad \frac{v_2}{R_g} = \frac{u}{R_{f2}} + 2I_S\sinh\frac{u}{nV_T}
```

## Assumptions and parameter selection

| Circuit | Values |
|---|---|
| Three-pole amplifier | 100 dB; poles 0.1, 1 and 10 MHz; $g_m$ = 40 mA/V, $C_1$ = 100 pF, $C_2$ = 5 pF |
| Follower | TL07x type: 3 MHz, $2\times10^5$, 125 Ω |
| Wien bridge | 10 kΩ, 10 nF; $R_g$ = 10 kΩ, $R_{f1}$ = 18 kΩ, $R_{f2}$ = 3.3 kΩ |
| Diodes | 1N4148 type: $I_S$ = 2.52 nA, $n$ = 1.752, 300 K |

- The amplifier values are my assumptions for a typical integrated amplifier.
- Signals in the stability part are small, so slew rate has no effect.
- In the time simulation of the oscillator the op-amp is ideal. Its bandwidth is treated separately.

## Methodology

1. `loopGain`, `loopPhase`, `stabilityMargins` and `closedLoopPoles` analyse any loop with real poles and zeros.
2. `closedLoopStep` gives the step response from the poles.
3. `amplifierData`, `millerPoles` and `compensate` cover compensation.
4. `followerLoop` and `isolationResistor` cover the capacitive load.
5. `wienData`, `limiterVoltage`, `simulateWien` and `wienAmplitude` cover the oscillator.
6. `wienWithOpAmp`, `feedbackNetwork` and `measureSine` cover accuracy.

### Design decisions

| Decision | Reason |
|---|---|
| Phase as a sum of arctangents | It cannot jump by 360° as the angle of a complex number does |
| All methods compared at 60° phase margin | Bandwidth can be compared fairly only at equal stability |
| Poles of the Miller stage from the full equation | The approximate formulas fail for small capacitors; they are used as a test instead |
| Diodes across part of the feedback resistor | Full diode limiting would distort much more |

## Software requirements

MATLAB R2024b. One test compares with the Control System Toolbox and is skipped without it. LTspice is needed only to repeat the reference simulations in [`ltspice/`](ltspice).

## Installation and execution

```matlab
% from the repository root
runAllProjects(11, 2)     % project 11 of Level-2
runAllTests(11, 2)
```

## Simulation graphs

![Uncompensated amplifier](figures/01_uncompensated.png)
![Compensation](figures/02_compensation.png)
![Capacitive load](figures/03_capacitive_load.png)
![Wien bridge](figures/04_wien_bridge.png)

## Numerical results

**Without compensation**, the largest stable loop gain is 122.2. The amplifier is stable only for closed-loop gains above 818.

| Closed-loop gain | Phase margin | Result |
|---|---|---|
| 10 000 | 54.9° | Stable |
| 1000 | 3.5° | Stable on paper, strong ringing |
| 100 | −33.7° | Oscillates |

**Compensation for a follower with 60° phase margin**

| Method | First pole | Bandwidth |
|---|---|---|
| Additional pole | 0.57 Hz | 51 kHz |
| First pole moved | 5.75 Hz | 511 kHz |
| Miller capacitor, 205 pF | 38.3 Hz | 3.6 MHz |

The Miller capacitor gives 71 times the bandwidth of an additional pole. It moves the second pole from 1 MHz to 59 MHz.

**Capacitive load on a follower**

| Load | Phase margin | Overshoot | Resistor for 60° |
|---|---|---|---|
| 100 pF | 77.1° | 0 % | Not needed |
| 1 nF | 35.9° | 34 % | 62 Ω |
| 10 nF | 11.8° | 72 % | 29 Ω |
| 100 nF | 3.7° | 90 % | 10 Ω |

**Wien-bridge oscillator.** It starts from 1 mV and settles after about 16 ms at 8.66 V peak and 1590.3 Hz. The describing function predicts the same 8.66 V. Distortion is 1.84 %.

| Gain at the start | Output | Distortion |
|---|---|---|
| 3.01 | 6.22 V | 0.29 % |
| 3.13 | 8.66 V | 1.84 % |
| 3.48 | 9.48 V | 2.83 % |

Low distortion needs a start gain just above 3. But then a resistor error of 1 % can prevent the start.

**Frequency accuracy.** With a 1 MHz op-amp, a design for 10 kHz gives 9.58 kHz. A design for 100 kHz gives only 71.7 kHz.

Full output: [`results/stability_oscillators_results.txt`](results/stability_oscillators_results.txt).

## Verification and validation

| Check | Result |
|---|---|
| Two-pole loop against the closed-form margin | Within 0.001° |
| Margins against `margin` of the Control System Toolbox | $10^{-4}$ relative |
| Critical gain: Routh, zero phase margin, and poles on the axis | All three agree |
| Miller poles against the approximate formulas | Within 2 % |
| Follower steps against LTspice, 100 mV | Within 0.02 mV |
| Oscillator amplitude: describing function against simulation | Within 0.2 % |
| Oscillator waveform against LTspice for 40 ms (63 periods) | Within 2 mV of 8.66 V |
| Start gain of 2.99 | Oscillation dies out |
| Automated tests | 13 pass |

**A lesson about reference data.** At first LTspice differed by 32 mV at the end. Two causes were found, and neither was in the oscillator equations:

1. *Time step.* The difference grew with time, so it was an error in frequency. With a step of 1 µs, the trapezoidal rule makes a relative frequency error of $(\omega h)^2/12 = 8\times10^{-6}$, or 0.33 µs after 40 ms. A step of 0.25 µs reduced the difference to 12 mV.
2. *Temperature.* The circuit ran at 26.85 °C, but LTspice takes diode data as measured at 27 °C and corrects them. This changes the saturation current by about 1 %. After both temperatures were set equal, 1.8 mV remained.

## Limitations

- Loops with complex poles or with several crossovers are not covered.
- Real op-amps have more poles near their crossover, so real margins are a few degrees smaller.
- Diode data change with temperature, by about −2 mV/K. The amplitude would drift.

## What I learned

- Stable and usable are different. A phase margin of 3.5° is stable, but the amplifier rings for a long time.
- Pole splitting is better than a dominant pole alone because it also moves the second pole away.
- When two simulators disagree, the pattern of the difference shows the cause.

## Interview questions

**Why is a follower the hardest case for stability?** All of the output is fed back, so the loop gain is at its largest.

**How do you estimate phase margin on the bench?** From the overshoot of a small step. About 10 % means roughly 60°, and more than 70 % means about 10°.

**Why does a larger load need a smaller isolation resistor?** The crossover frequency falls as the load rises, but more slowly than the frequency of the zero $1/(2\pi R_{iso}C_L)$. A smaller resistor is enough to put the zero near the crossover.

**Why does the oscillator not need an input signal?** Noise contains all frequencies. The loop amplifies only the one with the right phase.

**Wien bridge or phase-shift oscillator?** The phase-shift network needs a gain of 29 instead of 3. Its phase changes faster with frequency (0.58° against 0.38° per percent), so its frequency depends less on the amplifier phase. The Wien bridge is easier to tune.

## Possible future improvements

- Replace the diodes by a slow automatic gain control for lower distortion.
- Add a crystal oscillator.
- Add stability analysis with component tolerances.
