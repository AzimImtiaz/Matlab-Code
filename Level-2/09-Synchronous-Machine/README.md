# Project 09: Synchronous Machine

**Course:** EEE 243 – Energy Conversion II (Level-2)

## Project overview

This project analyses synchronous generators and motors. It finds the reactance from test readings, compares three methods for voltage regulation, draws the V-curves of a motor, uses that motor to correct the power factor of a plant, and finds the largest load step that the motor survives.

## Engineering problem statement

A synchronous machine runs at exactly one speed. Its field current controls voltage or reactive power, and its load angle controls active power. Three questions matter in practice. How much field current keeps the voltage constant? How much reactive power can a motor supply? When does the machine fall out of step?

## Objectives

- Calculate saturated and unsaturated reactance from the two standard tests.
- Compare the EMF, MMF and Potier methods and explain why they differ.
- Calculate the excitation that a plant needs for a target power factor.
- Separate the excitation and reluctance parts of salient-pole power.
- Find the stability limit for a sudden load and check it by simulation.

## Relevant theory

**Armature reaction.** Armature current makes its own magnetic field, which adds to the field of the rotor. A lagging current weakens the total field and a leading current strengthens it.

**Synchronous reactance.** If the iron is not saturated, armature reaction behaves like a reactance. Together with leakage reactance it gives $X_s$. With saturation this is only an approximation.

**Load angle.** Power depends on the angle $\delta$ between the excitation voltage $E$ and the terminal voltage $V$.

**Excitation.** At constant power, changing $E$ changes only the reactive power. A motor with high excitation supplies reactive power, like a capacitor.

## Mathematical derivations

**Reactance from tests.** At the same field current, the open-circuit test gives $E$ and the short-circuit test gives the current that $E$ drives through $X_s$:

```math
X_s = \frac{E_{oc}/\sqrt3}{I_{sc}}
```

The air-gap line gives the unsaturated value, and the real curve gives the saturated value.

**Regulation.** All three methods need the same two readings but treat them differently.

| Method | Leakage flux | Armature reaction | Saturation |
|---|---|---|---|
| EMF | Reactance | Reactance | Ignored |
| MMF | Treated as field current | Field current | Included |
| Potier | Reactance | Field current | Included |

For the Potier method, the air-gap voltage is $E_r = V + I(R_a + jX_l)$. It needs a field current $F_r$ from the open-circuit curve. Armature reaction in field amperes follows from the short-circuit test:

```math
F_a = I_{f,sc}(I) - \frac{\sqrt3\,IX_l}{k_{ag}}, \qquad \mathbf{F} = \mathbf{F}_r - \mathbf{F}_a
```

where $k_{ag}$ is the slope of the air-gap line. The MMF method is the same calculation with $X_l = 0$, so one function serves both.

**Power and reactive power (round rotor, no resistance).**

```math
P = \frac{3VE}{X_s}\sin\delta, \qquad Q = \frac{3V(V - E\cos\delta)}{X_s}
```

**Salient poles.** The current is divided into two axes. The voltage $V + jX_qI$ lies on the quadrature axis and gives $\delta$. Then

```math
P = \frac{EV}{X_d}\sin\delta + \frac{V^2}{2}\left(\frac1{X_q} - \frac1{X_d}\right)\sin2\delta
```

The second part does not need any excitation.

**Sudden load.** Without damping, the energy that the rotor loses before the new balance point must return before the unstable angle $\delta_u = \pi - \arcsin(T_1/T_{max})$. The limit is reached when both areas are equal:

```math
T_{max}(\cos\delta_0 - \cos\delta_u) = T_1(\delta_u - \delta_0)
```

## Governing equations

```math
\frac{d\delta}{dt} = p(\omega_s - \omega), \qquad
J\frac{d\omega}{dt} = T_{max}\sin\delta - T_{load} + D(\omega_s - \omega)
```

## Assumptions and parameter selection

| Machine | Data | Source |
|---|---|---|
| Generator, 45 kVA, 220 V, six-pole | Air-gap line 202 V at 2.20 A, open circuit 220 V at 2.84 A, short circuit 118 A and 152 A | [1] |
| Motor, 80 hp, 480 V, six-pole, delta | $E$ = 520 V, $X_s$ = 4.544 Ω, losses 5 hp | [2] |
| Salient-pole generator | $X_d$ = 1.0, $X_q$ = 0.6 per unit | Common textbook values |

Assumed by me, because the sources do not give them:

- Shape of the saturation curve between and beyond the readings (seventh power).
- Leakage reactance 0.1 per unit and armature resistance 0.02 Ω.
- Inertia 5 kg m² and damping 30 N m s/rad.

## Methodology

1. `generatorData`, `motorData` hold the machine data.
2. `fieldForVoltage`, `voltageForField` describe the open-circuit curve.
3. `synchronousReactance` and `voltageRegulation` evaluate the tests.
4. `motorPoint`, `excitationFor` and `correctPlant` cover motor operation.
5. `salientPole` and `powerAngle` cover the two-axis theory.
6. `stepLimit` and `simulateSwing` cover sudden loads.
7. `runReferenceSwing` repeats the load step with a MathWorks machine.

### Design decisions

| Decision | Reason |
|---|---|
| Saturation written as field current against voltage | It passes through the measured point exactly and needs no iteration in this direction |
| Armature reaction taken from the short-circuit test | No other data are needed, and a short circuit is reproduced exactly |
| Swing model with settled electrical currents | The swing is near 4 Hz, much slower than the electrical transients; the comparison shows the error |

## Software requirements

MATLAB R2024b. The comparison with the MathWorks machine needs Simulink and Simscape Electrical (Specialized Power Systems). Without them, the rest still runs and that test is skipped.

## Installation and execution

```matlab
% from the repository root
runAllProjects(9, 2)     % project 09 of Level-2
runAllTests(9, 2)
```

## Simulation graphs

![Machine tests](figures/01_machine_tests.png)
![Regulation](figures/02_regulation.png)
![Motor excitation](figures/03_motor_excitation.png)
![Salient pole](figures/04_salient_pole.png)
![Sudden load](figures/05_sudden_load.png)

## Numerical results

**Reactance.** 0.990 Ω unsaturated and 0.836 Ω saturated (0.92 and 0.78 per unit). The short-circuit ratio is 1.29.

**Voltage regulation at rated current**

| Power factor | EMF | MMF | Potier |
|---|---|---|---|
| 0.8 lagging | 72.7 % | 21.0 % | 23.0 % |
| Unity | 37.3 % | 12.2 % | 12.7 % |
| 0.8 leading | −12.1 % | −9.1 % | −11.2 % |

The EMF method is far too pessimistic because it ignores saturation. The field current must rise from 2.84 A at no load to 4.84 A at full load with 0.8 lagging.

**Power factor correction.** A plant takes 100 kW at 0.70 lagging. With the motor at 663 V instead of 520 V, the total reaches 0.95. The motor then supplies 48.3 kvar while it drives its full load. The price is 26 % more motor current, so it must be rated for 0.8 leading. The plant current falls from 232 A to 207 A.

**Salient poles.** The largest power is 1.884 per unit at 72.2°, compared with 1.775 at 90° for a round rotor. Without excitation, 0.333 per unit remains.

**Sudden load.** The motor can carry 1311 N m if the load rises slowly, but only 996 N m if it is applied suddenly to a motor running at 150 N m.

Full output: [`results/synchronous_machine_results.txt`](results/synchronous_machine_results.txt).

## Verification and validation

| Check | Result |
|---|---|
| Motor against [2]: 44.02 A, 76.24 A, 22.62°, 216 hp | Agrees to the printed digits |
| Generator example of [2]: 12.5°, 85.83 kvar, 2713 V | Agrees to the printed digits |
| Salient-pole example | 1.775 per unit at 19.44° |
| Three regulation methods without saturation | Identical, as theory requires |
| Load 0.1 % below and above the equal-area limit | Stable and unstable |
| Frequency of a small swing | Within 0.1 % of theory |
| MathWorks simplified synchronous machine, step to 500 N m | Load angle within 0.8° over a swing of 32° |
| Automated tests | 12 pass |

The 0.8° has two causes. The MathWorks model includes the electrical transient of the stator, and it receives constant power instead of constant torque.

## Limitations

- The regulation values depend on the assumed saturation curve and leakage reactance. With real data, a zero-power-factor test would supply both.
- Excitation is constant during a swing. A real voltage regulator would react.
- Field and damper circuits are represented only by the damping coefficient, so the first current peak after a fault cannot be calculated.

## What I learned

- Three textbook methods are one calculation with different places for the same armature reaction.
- A motor can do two jobs, but the current for reactive power uses part of its rating.
- A machine can fall out of step at a load that it could carry easily in steady state.

## Interview questions

**Why is a synchronous motor not self-starting?** The stator field passes the standing rotor 60 times per second at 60 Hz, so the average torque is zero. Damper bars start it as an induction motor.

**What happens if you increase the excitation of a generator on a large grid?** Active power stays the same because the turbine sets it. The generator delivers more reactive power, and the load angle falls.

**Why does a V-curve end on the left side?** With too little excitation the maximum power falls below the load, and the motor loses synchronism. For this motor at full load the limit is 200 V.

**What does a high short-circuit ratio tell you?** The reactance is low. The machine has a larger air gap, better stability and better regulation, but it is bigger and more expensive.

**Why does saturation improve regulation?** The voltage with the load removed cannot rise in proportion to the field current.

## Possible future improvements

- Add field and damper windings for fault currents.
- Add an automatic voltage regulator.
- Draw the capability curve with stator, rotor and stability limits.

## References

1. A. E. Fitzgerald, C. Kingsley, S. D. Umans, *Electric Machinery*, chapter "Synchronous Machines in Steady State", example on synchronous reactance.
2. A. Stolp, *ECE 3600 Synchronous Generator and Motor Examples*, examples 1 and 4, University of Utah. https://my.ece.utah.edu/~ece3600/Notes_3p_Sync_Ex.pdf
