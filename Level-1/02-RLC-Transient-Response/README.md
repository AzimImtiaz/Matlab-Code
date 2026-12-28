# Project 02: RLC Circuit Transient Response Simulator

**Course:** EEE 111 – Electrical Circuits-I (Level-1)

## Project overview

This project calculates how RC, RL, series RLC and parallel RLC circuits respond when a source is switched. Each second-order response is found three ways: an exact formula, a hand-written Runge-Kutta solver and, for the series circuit, a Simulink model.

## Engineering problem statement

Switching a circuit can cause voltages well above the supply. A designer needs to know how long the transient lasts, whether it oscillates and how large the peak is.

## Objectives

- Derive and solve the differential equations of all four circuits.
- Show underdamped, critically damped and overdamped behaviour.
- Calculate natural frequency and damping ratio.
- Compare analytical, numerical and Simulink results.

## Relevant theory

A capacitor voltage and an inductor current cannot change instantly, because that would need infinite current or voltage. They set the initial conditions. One storage element gives a first-order equation; two give a second-order equation, in which energy can move back and forth between $L$ and $C$.

## Mathematical derivations

**RC circuit.** KVL with $`i = C\,dv_C/dt`$ gives a first-order equation with this solution:

```math
RC\frac{dv_C}{dt} + v_C = V_s \;\Rightarrow\; v_C = V_s + (V_0 - V_s)e^{-t/\tau}, \quad \tau = RC
```

**RL circuit.** In the same way, $i = V_s/R + (I_0 - V_s/R)e^{-t/\tau}$ with $\tau = L/R$.

**Series RLC.** KVL is $`L\,di/dt + Ri + v_C = V_s`$. Substituting $`i = C\,dv_C/dt`$ and dividing by $LC$:

```math
\frac{d^2v_C}{dt^2} + 2\alpha\frac{dv_C}{dt} + \omega_0^2 v_C = \omega_0^2 V_s,
\qquad \alpha = \frac{R}{2L}, \quad \omega_0 = \frac{1}{\sqrt{LC}}
```

**Parallel RLC.** KCL gives the same form for $i_L$, but with $\alpha = 1/(2RC)$.

**The three cases.** Trying $e^{st}$ gives $s^2 + 2\alpha s + \omega_0^2 = 0$, so $s = -\alpha \pm \sqrt{\alpha^2 - \omega_0^2}$. With $y$ the distance from the final value and $\zeta = \alpha/\omega_0$:

| Case | Condition | Solution |
|---|---|---|
| Overdamped | $\zeta > 1$ | $y = A_1e^{s_1t} + A_2e^{s_2t}$ |
| Critically damped | $\zeta = 1$ | $y = (B_1 + B_2t)e^{-\alpha t}$ |
| Underdamped | $\zeta < 1$ | $y = e^{-\alpha t}(K_1\cos\omega_dt + K_2\sin\omega_dt)$, $\omega_d = \sqrt{\omega_0^2-\alpha^2}$ |

The constants come from $y(0)$ and $y'(0)$; see `secondOrderResponse.m`.

## Governing equations

The numerical solver and the Simulink model use the state equations

```math
\frac{dv_C}{dt} = \frac{i}{C}, \qquad \frac{di}{dt} = \frac{V_s - Ri - v_C}{L}
```

For a step from rest, the peak overshoot is $e^{-\pi\zeta/\sqrt{1-\zeta^2}}$.

## Assumptions and parameter selection

Components are ideal and linear, and switching is instantaneous at $t = 0$. With $L = 10$ mH and $C = 1$ µF, $\omega_0 = 10^4$ rad/s and critical damping falls at round values: 200 Ω in series and 50 Ω in parallel. Resistances were chosen to give $\zeta$ = 0.2, 1 and 2.5.

## Methodology

1. `rlcParameters` finds $\omega_0$, $\alpha$, $\zeta$ and the roots, and classifies the response.
2. `secondOrderResponse` evaluates the correct exact solution. Series and parallel circuits share it.
3. `rk4Solve` integrates the state equations without using the exact solution.
4. `buildRlcModel` creates the Simulink model from two integrators, and `simulateRlcModel` runs it.

## Software requirements

MATLAB R2024b. Simulink is needed only for the cross-check, which is skipped if it is missing.

## Installation and execution

```matlab
% from the repository root
runAllProjects(2)
runAllTests(2)
```

## Simulation graphs

![RC response](figures/01_rc_response.png)
![RL response](figures/02_rl_response.png)
![Series RLC step response](figures/03_series_rlc_step.png)
![Series RLC natural response](figures/04_series_rlc_natural.png)
![Parallel RLC step response](figures/05_parallel_rlc_step.png)
![Numerical checks](figures/06_numerical_checks.png)
![Simulink model](figures/07_simulink_model.png)

## Numerical results

The RC circuit ($\tau$ = 1 ms) reaches 63.2 % of its final voltage after one time constant and 99.3 % after five.

| Series R | $\zeta$ | Type | Overshoot |
|---|---|---|---|
| 40 Ω | 0.2 | Underdamped | 52.662 % |
| 200 Ω | 1.0 | Critically damped | 0 |
| 500 Ω | 2.5 | Overdamped | 0 |

With $\zeta$ = 0.2, a 10 V supply puts about 15.3 V across the capacitor.

Full output: [`results/rlc_transient_results.txt`](results/rlc_transient_results.txt).

## Verification and validation

| Check | Expected | Actual |
|---|---|---|
| Overshoot at $\zeta$ = 0.2 | 52.662 % from theory | 52.662 % from the waveform |
| RK4 against exact, 1 µs step | near zero | below 1 × 10⁻⁸ V |
| RK4 order of accuracy | 4 | 4.004 |
| Simulink against exact | near zero | 1.6 × 10⁻⁹ V |
| Automated tests | 12 pass | 12 pass |

The tests also check that an undamped circuit keeps its energy constant, that results stay continuous near critical damping, and that MATLAB's `ode45` agrees.

## Limitations

- Ideal components: no winding resistance, leakage or saturation.
- Constant sources only.
- Damping within 10⁻⁶ of 1 is treated as exactly critical, because the other two formulas lose accuracy there.

## What I learned

- Damping ratio alone decides the shape of the response; natural frequency sets its speed.
- The same resistor has opposite effects: raising $R$ adds damping in series and removes it in parallel.
- Halving an RK4 step reduces the error about 16 times.

## Possible future improvements

- Add pulse and sinusoidal sources.
- Compare with measurements from a breadboard circuit.
- Add settling time and rise time.
