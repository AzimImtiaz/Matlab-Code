# Project 08: Three-Phase Induction Motor

**Course:** EEE 243 – Energy Conversion II (Level-2)

## Project overview

This project analyses a 20 hp, 480 V, four-pole induction motor. It covers performance from the equivalent circuit, pull-out torque, the standard tests, four starting methods, variable-frequency speed control, and the electrical and mechanical transient of a direct start.

It builds on the three-phase work of Level-1 and on the DC machines of Level-2 Projects 01 and 03.

## Engineering problem statement

An induction motor is simple to build but not simple to apply. It draws a high current when it starts, its torque collapses beyond a certain load, and its speed is tied to the supply frequency. An engineer must predict all three before connecting it to a load.

## Objectives

- Calculate current, losses, torque and efficiency at any slip.
- Find the pull-out torque and show what rotor resistance changes.
- Recover the circuit parameters from test readings and judge the error.
- Compare starting methods by current **and** torque.
- Derive the voltage that a drive must supply at low frequency.
- Simulate the start and compare it with an independent machine model.

## Relevant theory

**Slip.** The stator field turns at $n_s = 60f/p$, where $p$ is the number of pole pairs. The rotor must turn more slowly, otherwise no voltage is induced in it. Slip is $s = (n_s - n)/n_s$.

**Power division.** The power that crosses the air gap divides in a fixed ratio. A part $s$ heats the rotor circuit and a part $1-s$ becomes mechanical. Low slip therefore means high efficiency.

**Rotor resistance.** It moves the pull-out torque to another slip but does not change its value.

**Voltage and frequency.** Flux is approximately $V/f$. A drive must reduce both together, or the core saturates.

## Mathematical derivations

**Air-gap power and torque.** All real power in $R_2/s$ comes through the air gap:

```math
P_{ag} = 3I_2^2\frac{R_2}{s}, \qquad T = \frac{P_{ag}}{\omega_s}
```

The rotor copper loss is $3I_2^2R_2 = sP_{ag}$, so the converted power is $(1-s)P_{ag}$.

**Pull-out torque.** Replace the stator and the magnetising branch by a Thévenin source $V_{th}$ with $R_{th} + jX_{th}$. Maximum power reaches $R_2/s$ when it equals the magnitude of the remaining impedance:

```math
s_{max} = \frac{R_2}{\sqrt{R_{th}^2 + (X_{th}+X_2)^2}}, \qquad
T_{max} = \frac{3V_{th}^2}{2\omega_s\left(R_{th} + \sqrt{R_{th}^2 + (X_{th}+X_2)^2}\right)}
```

$R_2$ appears only in the slip.

**Voltage boost.** At rated frequency the reactances are much larger than $R_1$. They fall with frequency but $R_1$ does not, so it takes a growing share of the voltage. Torque varies with $V^2$, so the voltage that keeps the pull-out torque is

```math
V(f) = V_N\frac{f}{f_N}\sqrt{\frac{T_{max}(f_N)}{T_{max}(f)}}
```

where $T_{max}(f)$ is calculated with constant $V/f$.

**Heat in the rotor.** For a start without load, the rotor turns $sP_{ag}$ into heat. Integrating over the start gives $\tfrac12J\omega_s^2$, the same as the kinetic energy, whatever the voltage.

## Governing equations

Transient model with complex space vectors in the stationary frame:

```math
\frac{d\psi_s}{dt} = v_s - R_1i_s, \qquad \frac{d\psi_r}{dt} = -R_2i_r + jp\omega\psi_r
```

```math
T = \tfrac32p\,\mathrm{Im}(\psi_s^*i_s), \qquad J\frac{d\omega}{dt} = T - T_{load}
```

## Assumptions and parameter selection

| Quantity | Value | Source |
|---|---|---|
| Rating | 20 hp, 480 V, 60 Hz, 4 poles, star | University of Utah example [1] |
| $R_1$, $X_1$ | 1.0 Ω, 2.0 Ω | [1] |
| $R_2$, $X_2$ | 0.6 Ω, 2.0 Ω | [1] |
| $X_m$ | 75 Ω | [1] |
| Friction and windage | 300 W | [1] |
| Full-load slip | 0.06 | [1] |
| Inertia of motor and load | 0.12 kg m² | Assumed |

- Core loss and saturation are neglected, as in the source.
- Rotor resistance and reactance do not change with slip.
- The supply is balanced and stiff.

## Methodology

1. `motorData` holds all parameters.
2. `solveMotor` solves the circuit for any slip, voltage, frequency and rotor resistance.
3. `maximumTorque` gives the Thévenin result.
4. `standardTests` and `parametersFromTests` model the tests and the hand calculation.
5. `startingMethods` and `voltageForFrequency` cover starting and drives.
6. `simulateMotor` solves the transient model.
7. `runReferenceMotor` builds the same start with MathWorks' machine block.

### Design decisions

| Decision | Reason |
|---|---|
| Exact circuit instead of the approximate one | The magnetising current is 15 % of full load, too large to move the branch |
| Test readings calculated from known parameters | The error of the hand method is then visible |
| Locked-rotor test at 15 Hz | In running, the rotor current has a low frequency; this is the usual recommendation |
| Fluxes as state variables | No derivative of current is needed, and the equations stay short |

## Software requirements

MATLAB R2024b. The comparison with the MathWorks machine needs Simulink and Simscape Electrical (Specialized Power Systems). Without them, the rest still runs and that test is skipped.

## Installation and execution

```matlab
% from the repository root
runAllProjects(8, 2)     % project 08 of Level-2
runAllTests(8, 2)
```

## Simulation graphs

![Characteristics](figures/01_characteristics.png)
![Starting](figures/02_starting.png)
![Variable frequency](figures/03_variable_frequency.png)
![Transient](figures/04_transient.png)

## Numerical results

**Full load.** 1692 rpm, 24.0 A at power factor 0.895, 14.86 kW output, efficiency 83.2 %. The pull-out torque is 115.5 N m, 1.35 times full load.

**Parameters from the tests**

| | $X_1 + X_2$ | $R_2$ | $X_m$ |
|---|---|---|---|
| True | 4.00 Ω | 0.600 Ω | 75.0 Ω |
| From tests | 4.02 Ω | 0.569 Ω | 74.7 Ω |

$R_2$ is 5 % low because the hand method ignores the magnetising branch in the locked-rotor test.

**Starting, relative to full load**

| Method | Line current | Torque |
|---|---|---|
| Direct on line | 2.72 | 0.45 |
| Star-delta | 0.91 | 0.15 |
| Autotransformer, 65 % | 1.15 | 0.19 |
| Rotor resistance, 3.47 Ω | 1.81 | 1.35 |

Only rotor resistance lowers the current and raises the torque. The star-delta row assumes a motor whose running connection is delta.

With a fan load, the star connection reaches only 874 rpm. The change to delta then draws 2.57 times full-load current, almost as much as direct starting. For this motor, star-delta starting would not solve the problem.

**Variable frequency**

| Frequency | Constant V/f | Pull-out torque | Boosted voltage |
|---|---|---|---|
| 60 Hz | 480 V | 115.5 N m | 480 V |
| 30 Hz | 240 V | 91.7 N m | 269 V |
| 15 Hz | 120 V | 61.5 N m | 164 V |
| 5 Hz | 40 V | 24.0 N m | 88 V |

At 5 Hz the motor needs more than twice the voltage of the simple V/f rule.

**Direct start.** The peak current is 122 A and the torque swings between −57 and 134 N m, while the steady-state value at standstill is only 38 N m. The rotor heat is 2.31 kJ, close to the kinetic energy of 2.20 kJ. The two are not exactly equal because the transient currents add heat.

Full output: [`results/induction_motor_results.txt`](results/induction_motor_results.txt).

## Verification and validation

| Check | Result |
|---|---|
| Nine published values at slip 0.06 [1] | Within 0.01 % |
| Input power = losses + converted power | $10^{-12}$ relative |
| Pull-out formula against a search over 50 001 slips | Within 0.1 % |
| Doubling $R_2$ doubles the pull-out slip and keeps the torque | Confirmed |
| Transient model after settling against the equivalent circuit | Torque and current within 0.01 % |
| Energy balance of the transient | Within 0.01 % |
| MathWorks Asynchronous Machine, same start | No difference visible in the printed digits |
| Automated tests | 9 pass |

The MathWorks block uses the same two-axis theory. The agreement shows that my equations are programmed correctly. It does not show that the theory fits a real motor, which has saturation and skin effect.

## Limitations

- Real cage motors use deep bars or double cages. Their starting torque is higher than the 0.45 calculated here, because rotor resistance rises with rotor frequency.
- Saturation is neglected. The voltage boost at 5 Hz would saturate a lightly loaded motor, so real drives make it depend on the load.
- Harmonics from an inverter are not included.

## What I learned

- Comparing starting methods by current alone is misleading. Torque falls by the same factor.
- The largest torque of a real start is far above the steady-state curve, which matters for shafts and couplings.
- The rotor resistance error in the standard test has a known direction and cause.

## Interview questions

**Why can an induction motor never run at synchronous speed by itself?** Without relative motion there is no induced rotor voltage, no rotor current and no torque.

**Why does starting current stay high until near full speed?** Leakage reactance limits the current, not $R_2/s$. The current falls only when $R_2/s$ becomes larger than the reactance.

**A drive runs well at 50 Hz but stalls at 5 Hz. What do you check?** The voltage boost. At 5 Hz with constant V/f, this motor has only 21 % of its pull-out torque.

**What happens if the load torque exceeds the pull-out torque?** The motor slows down, torque falls further, and it stalls with several times its rated current until the protection trips.

**Why is $R_2$ in the no-load test not visible?** The slip is about 0.0008, so $R_2/s$ is about 700 Ω and hardly affects the current.

## Possible future improvements

- Add a double-cage rotor.
- Add core loss and saturation.
- Add field-oriented control.

## References

1. A. Stolp, *ECE 3600 Induction Motor Examples*, example 4, University of Utah. https://my.ece.utah.edu/~ece3600/Notes_Ind_mot_Ex_fix.pdf
