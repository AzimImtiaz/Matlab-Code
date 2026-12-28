# Project 01: DC Motor Modelling and Speed Control Simulator

**Course:** EEE 233 – Electrical Machines-I (Level-2)

## Project overview

This project models a 5 HP separately excited DC motor from its circuit and torque equations. It then uses the model for the main DC motor topics of the course: torque-speed characteristics, starting, speed control and braking. A closed-loop controller holds the speed when the load changes.

The equations are solved in MATLAB with `ode45` and checked against two Simulink models, one of which is MathWorks' own DC machine block.

## Engineering problem statement

A DC motor connected directly to its supply draws several times its rated current at standstill, and its speed falls when load is added. A usable drive has to limit the current, set the speed efficiently and hold it under load.

## Objectives

- Derive the armature, back-EMF and torque equations and find the operating point.
- Compare armature-voltage, armature-resistance and field control.
- Design a stepped starter that keeps the current between two limits.
- Design a current and speed controller and explain every gain.
- Compare dynamic, plugging and regenerative braking.
- Verify the model against theory and an independent implementation.

## Relevant theory

**Construction.** The field winding on the stator sets up a steady flux. The armature winding on the rotor carries the load current. The commutator reverses each armature coil's current as it passes the brushes, so the torque always acts in the same direction.

**Principle.** A current-carrying conductor in the field feels a force, which gives torque. The same conductors move through the field, so a voltage is induced in them. This **back EMF** opposes the supply. When load slows the motor, back EMF falls, current rises, and torque increases until it matches the load.

**Separate excitation.** The field has its own supply, so flux does not depend on armature current. This makes torque proportional to armature current, which is why the machine is easy to control.

## Mathematical derivations

**Back EMF and torque.** With constant flux, $E_a = K\omega$ and $T_e = K i_a$. The constant $K$ is the same in both, because the electrical power converted must equal the mechanical power produced: $E_a i_a = T_e\omega$. Here $K = L_{af}I_f$, where $I_f = V_f/R_f$.

**Torque-speed characteristic.** In steady state $di_a/dt = d\omega/dt = 0$. Eliminating $i_a$ from the governing equations below gives

```math
\omega = \frac{KV - R(T_L + T_f)}{K^2 + RB}, \qquad i_a = \frac{T_L + T_f + B\omega}{K}
```

This is a straight line. The voltage $V$ shifts it, the resistance $R$ makes it steeper, and $K$ (field) changes both.

**Starter resistance.** The current swings between $I_1$ just after a section is cut out and $I_2$ just before the next. Speed, and so back EMF, is the same on both sides of a switching instant, so $I_2R_k = I_1R_{k+1}$. The resistances form a geometric series:

```math
R_1 = \frac{V}{I_1}, \qquad \frac{R_k}{R_{k+1}} = \gamma = \frac{I_1}{I_2} = \left(\frac{R_1}{R_a}\right)^{1/n}
```

**Current loop.** Adding $K\omega$ to the controller output cancels the back EMF and leaves the plant $1/(L_as + R_a)$. Choosing $K_p = \omega_{ci}L_a$ and $K_i = \omega_{ci}R_a$ cancels its pole, so the closed loop is simply $\omega_{ci}/(s + \omega_{ci})$.

**Speed loop.** The remaining plant is nearly $K/(Js)$. $K_p = \omega_{cs}J/K$ sets the crossover at $\omega_{cs}$, and $`K_i = K_p\,\omega_{cs}/5`$ puts the PI zero a factor of 5 below it.

```math
\text{Phase margin} \approx 90^\circ - \tan^{-1}\tfrac{1}{5} - \tan^{-1}\tfrac{1}{5} = 67.4^\circ
```

**Set-point weight.** The closed-loop poles satisfy $s^2 + \omega_{cs}s + \omega_{cs}^2/5 = 0$, so they lie at $`0.276\,\omega_{cs}`$ and $`0.724\,\omega_{cs}`$. An ordinary PI puts a zero at $`0.2\,\omega_{cs}`$, slower than both, and that zero causes overshoot. If the proportional term acts on $`b\,\omega_{ref} - \omega`$, the zero moves to $`0.2\,\omega_{cs}/b`$. Choosing $b = 0.2/0.276 = 0.724$ cancels the slow pole.

**Braking.** Every method makes the armature current negative, so the torque opposes the rotation. They differ in the voltage applied, and so in where the energy goes:

| Method | Applied voltage | Initial current | Energy goes to |
|---|---|---|---|
| Dynamic | $0$ | $-E_a/(R_a+R_{ext})$ | Resistor and armature |
| Plugging | $-V$ | $-(V+E_a)/(R_a+R_{ext})$ | Resistor and armature, plus more from the supply |
| Regenerative | slightly below $E_a$ | $-(E_a-V)/R_a$ | Armature, and back to the supply |

The energy plugging takes from the supply can be found by hand. Without friction, $`K\int i_a\,dt = -J\omega_0`$, so $W = VJ\omega_0/K = 963$ J, which is 2.6 times the kinetic energy.

## Governing equations

```math
L_a\frac{di_a}{dt} = V - (R_a + R_{ext})i_a - K\omega
\qquad
J\frac{d\omega}{dt} = Ki_a - B\omega - (T_f + T_L)\,\mathrm{sgn}(\omega)
```

The first is Kirchhoff's voltage law around the armature. The second is Newton's second law for rotation.

## Assumptions and parameter selection

The constants are preset 01 (5 HP, 240 V, 1750 rpm, 300 V field) of the Simscape Electrical DC Machine block. They were chosen because they describe a real motor size and can be checked: the equations must return the nameplate speed and power.

| Quantity | Value | Quantity | Value |
|---|---|---|---|
| Armature resistance $R_a$ | 2.581 Ω | Inertia $J$ | 0.02215 kg m² |
| Armature inductance $L_a$ | 28 mH | Viscous friction $B$ | 0.002953 N m s/rad |
| Field resistance $R_f$ | 281.2 Ω | Coulomb friction $T_f$ | 0.5161 N m |
| Mutual inductance $L_{af}$ | 0.9483 H | EMF/torque constant $K$ | 1.0117 V s/rad |

- Flux is proportional to field current (no magnetic saturation), and armature reaction is ignored.
- Temperature, and so resistance, is constant.
- The load is passive: it opposes motion, as friction does.
- The controller's converter is an ideal, averaged 300 V four-quadrant chopper with an assumed 10 kHz switching frequency.

## Methodology

1. `motorParameters` holds the constants; `motorDerivatives` holds the two state equations.
2. `steadyState` evaluates the closed-form operating point.
3. `designStarter` picks the smallest number of sections for which $I_2$ still exceeds rated current by 10 %.
4. `designController` calculates the gains; `simulateClosedLoop` adds the limits and anti-windup.
5. `buildSimulinkModel` creates the same drive from basic Simulink blocks.
6. `simulateBraking` stops the motor by each braking method, all with the same current limit.
7. `runReferenceMachine` runs MathWorks' DC Machine block for comparison.

### Design decisions

| Decision | Reason |
|---|---|
| Two nested loops, not one | The inner loop lets the current be limited directly, which protects the commutator and converter |
| Current limit of twice rated | Gives strong acceleration; a common short-time overload level |
| 300 V DC link | At rated speed and the current limit the motor needs $185 + 109 = 294$ V |
| Current loop at 100 Hz | One hundredth of the switching frequency, so averaging the chopper is reasonable |
| Speed loop five times slower | The current loop then looks almost instantaneous to it |
| Fast anti-windup (rate $\omega_{cs}$) | See below |
| $\mathrm{sgn}(\omega)$ replaced by $\tanh(\omega/0.1)$ | A sudden jump at zero speed makes the solver chatter; the result is unchanged above about 0.3 rad/s |

**A problem found by testing.** The first controller overshot by 9 % on a 1000 rpm step. While the current was limited, its anti-windup let the integrator charge towards the full 42 A, and only overshoot could discharge it. Faster anti-windup removed this. Small steps, which never reach the limit, still overshot by 14 % because of the PI zero, and the set-point weight removed that. Steps from 50 to 1750 rpm now have no visible overshoot.

## Software requirements

MATLAB R2024b with Control System Toolbox. Simulink is needed for the block-diagram check, and Simscape Electrical for the MathWorks machine check. The main script skips a check whose product is missing.

## Installation and execution

```matlab
% from the repository root
runAllProjects(1, 2)      % project 01 of Level-2
runAllTests(1, 2)
```

## Simulation graphs

![Torque-speed characteristics](figures/01_torque_speed.png)
![Starting](figures/02_starting.png)
![Closed-loop response](figures/03_closed_loop.png)
![Speed loop Bode plot](figures/04_speed_loop_bode.png)
![Cross-check with the MathWorks machine](figures/05_cross_check.png)
![Simulink model](figures/06_simulink_model.png)
![Motor subsystem](figures/07_simulink_motor.png)
![Braking](figures/08_braking.png)

## Numerical results

**Rated point.** 21.16 A, 1750.0 rpm and 3728 W, with an efficiency of 69.1 % including the 320 W field.

| 1000 rpm at rated torque | Setting | Efficiency |
|---|---|---|
| Lower armature voltage | 160.0 V | 58.1 % |
| Added armature resistance | 3.83 Ω | 39.9 % |

Both give the same speed, but the resistor wastes 1675 W. Field weakening to 80 % raises the speed to 2023 rpm, but at rated torque the current rises to 125 % of rated. Above rated speed the torque must therefore be reduced.

| Starting against rated torque | Peak current |
|---|---|
| Direct on line | 76.0 A (3.6 × rated) |
| Two-section starter, 1.85 Ω + 1.25 Ω | 40.2 A (1.9 × rated) |

$V/R_a$ predicts 93 A for the direct start. The simulated peak is lower because the inductance delays the current while the motor is already gaining speed.

**Closed loop.** When rated load is applied at 1750 rpm, the speed dips by 57 rpm and is back within 1 % after 59 ms. The steady-state error is zero because of the integral term.

**Braking** from 1750 rpm to 17.5 rpm without shaft load. The kinetic energy is 372 J.

| Method | Time | Energy from supply |
|---|---|---|
| Dynamic | 340 ms | 0 |
| Plugging | 121 ms | 931 J |
| Regenerative, at the 42 A limit | 168 ms | 8 J returned |
| Regenerative, at rated current | 238 ms | 165 J returned |

Hard regenerative braking returns almost nothing: at 42 A the armature resistance turns nearly all the energy into heat. Halving the current recovers 44 % of the kinetic energy and takes 70 ms longer.

Full output: [`results/dc_motor_results.txt`](results/dc_motor_results.txt).

## Verification and validation

| Check | Expected | Actual |
|---|---|---|
| Speed at rated voltage and torque | 1750 rpm (nameplate) | 1750.0 rpm |
| Electrical input = output + losses | equal | within 10⁻¹² (relative) |
| Transient without Coulomb friction | transfer function | within 10⁻³ rad/s |
| Speed-loop phase margin | 67.4° by hand | 67.4° |
| Simulink block diagram, closed loop | near zero difference | 0.012 rad/s, 0.03 A |
| MathWorks DC Machine block, open loop | near zero difference | 0.00087 rad/s, 0.0024 A |
| Energy balance while braking | equal | within 0.5 J |
| Automated tests | 27 pass | 27 pass |

The differences are the largest over the whole run, not only at the end. The tests also check energy conservation during a start, the starter's current limits, and the controller's current and voltage limits.

These checks show that the equations are solved correctly. The model has not been compared with measurements from a real motor.

## Limitations

- No magnetic saturation, so field control above 100 % field current would be wrong.
- No armature reaction, brush voltage drop or iron loss, so the real efficiency would be a little lower.
- The chopper is averaged: there is no current ripple or switching loss.
- Speed and current are measured perfectly, without noise or delay.
- Shunt, series and compound connections are not covered.

## What I learned

- Back EMF is what regulates a DC motor. Without it, at standstill, only the small armature resistance limits the current.
- Resistance control and voltage control can give the same speed at very different cost.
- Regenerative braking saves energy only if the current is kept moderate, because copper loss grows with its square.
- A controller tuned with linear theory can still overshoot once a limit is reached, so limits must be part of the design.
- A check can pass for the wrong reason. An early Simulink comparison only covered the end of the run, because the log had been cut short. The comparison now fails if either run is incomplete.

## Interview questions

**Why are the EMF constant and torque constant equal?** Energy conservation: the converted power is $E_ai_a$ electrically and $T_e\omega$ mechanically. In SI units this forces the same $K$.

**Why does weakening the field increase speed?** The motor speeds up until $K\omega$ is again close to the supply voltage. With a smaller $K$ that needs a higher speed. The price is less torque per ampere.

**What happens if the field is lost?** $K$ becomes very small. A lightly loaded motor accelerates to a dangerous speed, so field-loss protection is used.

**Why not use only a proportional speed controller?** Load torque needs current, and a proportional controller only produces current if there is a speed error. The integral term supplies the current at zero error.

**Why feed back-EMF forward?** Back EMF acts as a disturbance on the current loop that grows with speed. It can be calculated from the measured speed, so it is cancelled directly.

**Why must plugging be switched off at zero speed?** The supply is reversed, so the motor would accelerate in the opposite direction. A zero-speed relay disconnects it.

**Why does dynamic braking fade?** Its current is proportional to back EMF, so the torque falls with speed. Friction or a mechanical brake finishes the stop.

## Possible future improvements

- Add shunt, series and compound connections.
- Replace the averaged chopper with a switching model and study current ripple.
- Add a magnetisation curve and compare with laboratory measurements from EEE 234.
