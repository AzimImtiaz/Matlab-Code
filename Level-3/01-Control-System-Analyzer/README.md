# Project 01: Control System Design and Stability Analyzer

**Course:** EEE 359 – Control Systems (Level-3 Term-I)

## Project overview

This project builds the main tools of the control course from their definitions: block-diagram algebra, Mason's rule, the Routh array, root locus, Bode margins, the Nyquist criterion, compensators and PID tuning. All of them are applied to one practical system, a DC motor that must hold an angle against a load.

The same stability limit is found in four different ways. The PID gains are then tuned by three published rules and by a constrained optimisation, and compared under conditions the optimiser has not seen.

## Engineering problem statement

A position servo must turn by 1 rad quickly, without large overshoot, and stay there when a load torque is applied. The motor voltage is limited to 24 V and the angle is measured by an encoder with finite resolution. Which controller and which gains should be used, and how close is the loop to instability?

## Learning objectives

- Derive transfer functions of electrical, mechanical and electromechanical systems.
- Reduce a signal flow graph with Mason's rule.
- Find stability limits with Routh, root locus, Bode and Nyquist, and explain why they agree.
- Design lead and lag compensators for a given error and phase margin.
- Compare P, PI, PD and PID control, and tuning rules with optimisation.

## Engineering theory

**Feedback.** With loop gain $`L = CG`$, the closed loop is $`L/(1+L)`$. High loop gain makes the output follow the reference and suppresses disturbances. The poles of the closed loop are the roots of $`1 + L(s) = 0`$. If one of them has a positive real part, the system is unstable.

**Why a servo can become unstable.** The motor adds phase lag: 90° from the integration of speed to angle, up to 90° from the inertia and up to 90° from the armature inductance. When the total reaches 180°, the feedback acts in the wrong direction. If the loop gain is still 1 there, the oscillation sustains itself.

**Controller terms.** P reacts to the present error. I adds up the past error and removes the steady-state error. D reacts to the rate of change; it adds phase lead and damping but amplifies measurement noise.

**Sensitivity peak.** $`M_s = \max|1/(1+L)|`$ is the inverse of the smallest distance between the Nyquist curve and the point −1. A value below about 1.7 is considered robust.

## Mathematical derivations

**Motor transfer function.** Transforming the armature and torque equations and eliminating the current gives

```math
G(s) = \frac{\Theta(s)}{V(s)} = \frac{K}{s\left[(Js+b)(Ls+R)+K^2\right]}
```

**Ultimate gain by Routh.** The characteristic equation is $`JLs^3 + (Lb+RJ)s^2 + (Rb+K^2)s + K_pK = 0`$. For a cubic, all roots are in the left half plane if the product of the inner coefficients exceeds the product of the outer ones:

```math
K_u = \frac{(Lb+RJ)(Rb+K^2)}{JLK}, \qquad \omega_u = \sqrt{\frac{Rb+K^2}{JL}}
```

**Mason's rule.** $`T = \sum P_k\Delta_k/\Delta`$ with $`\Delta = 1 - \sum L_i + \sum L_iL_j - \dots`$, where the products contain only loops that do not touch. $`\Delta_k`$ leaves out the loops that touch path $`k`$.

**Breakaway points.** On the locus $`K = -D(s)/N(s)`$. Two branches meet where $`dK/ds = 0`$, so $`N'D - ND' = 0`$.

**Nyquist.** By the argument principle, the number of clockwise encirclements of −1 is $`N = Z - P`$. The contour must pass poles on the imaginary axis on a small semicircle.

**Lead compensator.** $`C = K(1+aTs)/(1+Ts)`$ has its largest phase $`\sin\varphi_m = (a-1)/(a+1)`$ at $`\omega = 1/(T\sqrt a)`$, where its gain is $`K\sqrt a`$. The program solves for the $`\varphi_m`$ that gives exactly the required margin, instead of adding a guessed safety angle.

**Tuning rules**

| Method | $`K_p`$ | $`T_i`$ | $`T_d`$ |
|---|---|---|---|
| Ziegler-Nichols PID | $`0.6K_u`$ | $`T_u/2`$ | $`T_u/8`$ |
| Tyreus-Luyben PID | $`K_u/2.2`$ | $`2.2T_u`$ | $`T_u/6.3`$ |
| SIMC (series form) | $`1/[k_v(\tau_c+\theta)]`$ | $`4(\tau_c+\theta)`$ | $`T_m`$ |

For SIMC the fast electrical lag is treated as a delay $`\theta`$ = 2.5 ms, and $`\tau_c = 4\theta`$.

**Optimisation.** The cost is the time-weighted error of the reference step and of the load step, with three limits:

```math
\min_{K_p,K_i,K_d} \int t\,|e|\,dt \quad\text{with}\quad M_s \le 1.7,\ \ \text{overshoot} \le 10\,\%,\ \ K_p + \frac{K_d}{T_f} \le \frac{1\ \text{V}}{q}
```

The last limit means that one encoder step $`q`$ may change the motor voltage by at most 1 V.

## Governing equations

```math
L\frac{di}{dt} = v - Ri - K\omega, \qquad J\frac{d\omega}{dt} = Ki - b\omega - T_L, \qquad \frac{d\theta}{dt} = \omega
```

```math
v = \mathrm{sat}\left(K_p e + K_i\int e\,dt - K_d\,\frac{s}{T_fs+1}\,\theta\right), \qquad e = \theta_{ref} - \theta
```

## Variables and SI units

| Symbol | Meaning | Value |
|---|---|---|
| $`R`$, $`L`$ | Armature resistance, inductance | 2 Ω, 5 mH |
| $`K`$ | Torque and back-EMF constant | 0.05 N m/A = 0.05 V s/rad |
| $`J`$, $`b`$ | Inertia, viscous friction | 2·10⁻⁴ kg m², 10⁻⁴ N m s/rad |
| $`v`$, $`i`$, $`\omega`$, $`\theta`$ | Voltage (V), current (A), speed (rad/s), angle (rad) | states and input |
| $`T_L`$ | Load torque | 0.1 N m |
| $`T_f`$, $`q`$ | Derivative filter, encoder step | 1 ms, 2π/4096 rad |

## Assumptions and parameter selection

- The motor constants are assumed typical values of a small servo motor, not a specific product.
- Friction is viscous only. There is no backlash, Coulomb friction or shaft flexibility.
- The amplifier is an ideal voltage source with a 24 V limit.
- The controller works in continuous time. Sampling delay is not included.
- The derivative acts on the measured angle, so a reference step causes no voltage spike.

## System architecture

```mermaid
flowchart LR
  P[servoParameters] --> G[plantModel]
  G --> A["Analysis: routhTable, rootLocusData,<br/>loopMargins, nyquistCount, masonGain"]
  G --> D["Design: designCompensator,<br/>tunePid, optimisePid"]
  D --> S["simulateServo (RK4)"]
  D --> M["buildServoModel (Simulink)"]
  S --> C[servoPerformance]
  M --> C
```

## Implementation methodology

1. `makeTf`, `connectTf` and `evalTf` hold transfer functions as polynomials and join them.
2. `masonGain` searches all forward paths and loops and applies Mason's rule.
3. `routhTable` handles a zero in the first column and a row of zeros. `ultimateGain` uses it in a bisection.
4. `rootLocusData`, `loopFrequency`, `loopMargins` and `nyquistCount` cover the graphical methods.
5. `stepResponse` advances the state with the matrix exponential, so it has no integration error.
6. `simulateServo` includes the voltage limit, anti-windup and encoder. `optimisePid` calls it repeatedly.

| Design decision | Reason |
|---|---|
| Phase as a sum of pole and zero angles | It cannot jump by 360° as `angle` does |
| Search on the logarithm of the gains | Gains stay positive, and 1 → 2 counts as much as 10 → 20 |
| Three starting points for the optimiser | If all end at the same cost, the result is probably not a local minimum |
| Same derivative filter for every controller | Noise can then be compared fairly |

## Software requirements

MATLAB R2024b. Simulink is needed for the block-diagram check and the Control System Toolbox for two reference tests; both are skipped if missing.

## Installation and execution

```matlab
% from the repository root
runAllProjects(1, 3)      % project 01 of Level-3
runAllTests(1, 3)
```

## Simulation figures

![Time response](figures/01_time_response.png)
![Signal flow graph](figures/02_signal_flow_graph.png)
![Root locus](figures/03_root_locus.png)
![Bode and Nyquist](figures/04_bode_nyquist.png)
![Lead and lag](figures/05_lead_lag.png)
![Controller types](figures/06_controller_types.png)
![Tuning methods](figures/07_tuning_methods.png)
![Robustness](figures/08_robustness.png)
![Simulink model](figures/09_simulink_model.png)

## Numerical results

**Stability limit.** $`K_u`$ = 21.63 V/rad at 51.96 rad/s.

**Compensators** for a velocity constant of 100 s⁻¹:

| Network | Phase margin | Crossover | Overshoot | Settling (2 %) |
|---|---|---|---|---|
| Gain only | 11.2° | 25.7 rad/s | 73.3 % | 1.48 s |
| Lead | 50.0° | 41.1 rad/s | 22.3 % | 0.15 s |
| Lag | 50.0° | 4.6 rad/s | 22.1 % | 3.10 s |

**Controllers** for a 1 rad step and 0.1 N m load:

| Controller | Phase margin | $`M_s`$ | Overshoot | Rise time | Largest load error | ITAE (mrad s²) |
|---|---|---|---|---|---|---|
| ZN, P | 5.3° | 11.05 | 86 % | 29 ms | oscillates | 130 |
| ZN, PI | −9.8° | – | unstable | – | – | – |
| ZN, PD | 37.2° | 1.60 | 27 % | 29 ms | 294 mrad, then 231 mrad permanent | 43.6 |
| ZN, PID | 15.6° | 3.80 | 80 % | 27 ms | 370 mrad | 31.4 |
| Tyreus-Luyben PID | 36.4° | 1.62 | 39 % | 37 ms | 468 mrad | 26.7 |
| SIMC PID | 60.5° | 1.26 | 15 % | 48 ms | 200 mrad | 16.9 |
| Optimised PID | 47.5° | 1.37 | 10 % | 27 ms | 120 mrad | 12.1 |

**Conditions not used for tuning**

| Controller | Overshoot, inertia × 3 | Error with 5 Hz torque ripple | Voltage chatter from encoder |
|---|---|---|---|
| Ziegler-Nichols | unstable | 416 mrad | 0.064 V |
| Tyreus-Luyben | 73 % | 330 mrad | 0.035 V |
| SIMC | 38.5 % | 104 mrad | 0.068 V |
| Optimised | 37.8 % | 72 mrad | 0.068 V |

Full output: [`results/control_results.txt`](results/control_results.txt).

## Result interpretation

- **Ziegler-Nichols PI makes this servo unstable.** The rule was made for processes without an integrator. The motor already contributes 90° of lag from integration, and the PI controller adds more. A tuning rule must fit the plant.
- **Lead and lag reach the same margin at opposite prices.** Lead raises the crossover and is about 20 times faster to settle, but it amplifies noise. Lag keeps the noise low but leaves a slow tail.
- **The optimised PID has 28 % less ITAE than SIMC** with the same noise gain. It uses more of the available robustness ($`M_s`$ 1.37 instead of 1.26). With three times the inertia the two overshoot equally, so the gain is in speed and load rejection and not in robustness.
- **The encoder limits the performance.** The optimiser ends at the noise and overshoot limits, not at the $`M_s`$ limit. A finer encoder would allow a faster loop.

## Verification and validation

| Check | Result |
|---|---|
| Ultimate gain: Routh bisection, hand formula, Bode gain margin | Agree within 10⁻⁷ |
| Routh array against `roots`, 500 random polynomials | Same number of unstable roots in all |
| Mason's rule against a matrix solution and block algebra | Within 10⁻¹⁰ |
| Nyquist count against closed-loop roots, 20 loops | All agree |
| Gain and phase margins against `margin` | Within 10⁻⁴ (accuracy of `margin`) |
| Nonlinear simulation without saturation against linear theory | Within 10⁻⁷ rad |
| Energy balance of the motor | Within 0.2 % |
| Simulink block diagram | 8·10⁻⁵ rad |
| Automated tests | 24 pass |

**An error found by cross-checking.** The first Nyquist counter reported a stable loop at 1.5 $`K_u`$, although Routh showed two unstable poles. The frequency grid was scaled by the loop gain and skipped everything below 80 rad/s, including the crossover. The grid now starts at the indentation radius, and this servo is one of the test cases.

The checks show that the equations are solved correctly. The model has not been compared with a real motor.

## Limitations

- No Coulomb friction or backlash. In a real servo, these cause a small steady oscillation with integral action.
- No sampling delay. A digital controller at 1 kHz would lose about 1.5° of phase margin at 50 rad/s.
- The optimum depends on the chosen cost and limits. It is not "the best PID".
- Root locus branches are matched by distance, which can swap two branches exactly at a breakaway point.

## What I learned

- Routh, root locus, Bode and Nyquist are four views of one equation, $`1 + L(s) = 0`$.
- A tuning rule is only as good as the match between its assumed plant and the real one.
- An optimiser uses every freedom it is given. Without an overshoot limit, it returned a controller with 38 % overshoot.
- Two methods that should agree are the best debugging tool.

## Interview questions

**What does a phase margin of 50° mean?** At the frequency where the loop gain is 1, the loop could lose another 50° of phase before it oscillates. It gives roughly 20 % overshoot.

**Why does the PD controller leave an error under load?** Holding torque needs current, so it needs voltage. Without an integral term, voltage exists only if there is an error: $`e = T_LR/(K K_p)`$ = 231 mrad.

**Why is the derivative taken from the output?** A step in the reference has an infinite derivative. The output cannot jump, so its derivative is smooth.

**What is integrator windup?** While the voltage is limited, the error persists and the integral keeps growing. The output then overshoots until the integral has discharged. Here the difference between limited and unlimited voltage is fed back to stop it.

**What does a row of zeros in the Routh array mean?** The polynomial contains roots symmetric to the origin, usually a pair on the imaginary axis: the system is at the stability limit.

## Future development

- Add friction and backlash and study limit cycles with describing functions.
- Discretise the controller and compare with a sampled-data design.
- Add state feedback with an observer, and compare with the PID controller.
