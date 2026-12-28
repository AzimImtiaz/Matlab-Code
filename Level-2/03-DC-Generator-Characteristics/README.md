# Project 03: DC Generator Characteristics

**Course:** EEE 233 – Electrical Machines-I (Level-2)

## Project overview

This project explains how a self-excited DC generator starts from almost nothing and what happens to its voltage under load. It models a 10 kW, 230 V, 1500 rpm machine with magnetic saturation, residual flux and armature reaction. It compares separately excited, shunt and compound connections.

## Engineering problem statement

A shunt generator supplies its own field, so its field current depends on the voltage that the field creates. The machine may fail to build up, settle at an unexpected voltage or collapse when overloaded. An engineer needs to know the conditions for each case.

## Objectives

- Find the no-load voltage from the open-circuit curve and the field circuit.
- Calculate the critical field resistance and the critical speed.
- Simulate the voltage build-up in time.
- Compare the load characteristics and regulation of four connections.
- Find the largest current a shunt generator can deliver.

## Relevant theory

**Self-excitation.** Residual flux gives a few volts at zero field current. That voltage drives a small field current, which increases the flux and so the voltage. Saturation stops the growth where the open-circuit curve crosses the field-resistance line.

**Conditions for build-up.** There must be residual flux, the field must be connected so that its current strengthens that flux, the field resistance must be below the critical value, and the speed must be above the critical value.

**Voltage drop under load.** Three effects add up in a shunt machine: armature resistance, armature reaction, and the lower field current caused by the first two. A separately excited machine has only the first two.

**Compounding.** A series field carries the armature current and adds flux as load increases. With the right number of turns, full-load voltage equals no-load voltage (flat compound).

## Mathematical derivations

The open-circuit curve is modelled with a Froehlich equation plus residual voltage:

```math
E(I_f) = \frac{n}{n_0}\left(E_r + \frac{aI_f}{b + I_f}\right)
```

**Critical resistance.** Without residual voltage, the curve starts with slope $a/b$. The resistance line must be less steep, so $R_{f,crit} = a/b - R_a$. The slope is proportional to speed, so $n_{crit} = n_0(R_f + R_a)b/a$.

**Load characteristic.** Let $x$ be the effective field current, including armature reaction and the series field:

```math
x = \frac{V}{R_f} + \left(\frac{N_s}{N_f} - k_{AR}\right)I_a, \qquad V = E(x) - RI_a
```

Eliminating $V$ gives a quadratic in $x$, so both solutions are exact and no iteration is needed.

**Breakdown.** The two solutions meet where the discriminant is zero. With $q = R_fb$, the largest armature current of the shunt machine is

```math
I_{a,max} = \frac{(\sqrt{a} - \sqrt{q})^2 + E_r}{R_a + R_fk_{AR}}
```

## Governing equations

Build-up is a first-order nonlinear equation in the field flux linkage $\lambda$:

```math
\frac{d\lambda}{dt} = E(I_f) - (R_f + R_a)I_f, \qquad \lambda = \frac{L_fbI_f}{b + I_f}
```

The flux linkage saturates with the same curve as the voltage, because both come from the same flux.

## Assumptions and parameter selection

| Parameter | Value | Parameter | Value |
|---|---|---|---|
| Rated output | 10 kW, 43.5 A | Armature resistance | 0.25 Ω |
| Rated voltage, speed | 230 V, 1500 rpm | Series field resistance | 0.05 Ω |
| Residual voltage | 8 V | Shunt field circuit | 115 Ω |
| Curve constants $a$, $b$ | 340 V, 0.9 A | Unsaturated field inductance | 30 H |

- **The parameters are illustrative.** They are typical for this size and do not describe a real machine.
- Armature reaction is treated as a loss of field current of 3 mA per ampere of armature current. In a real machine it is nonlinear.
- Speed is constant. Hysteresis and brush voltage drop are neglected.

## Methodology

1. `openCircuitVoltage` evaluates the magnetisation curve at any speed.
2. `criticalValues` gives the limits for self-excitation.
3. `simulateBuildUp` integrates the field equation from residual flux.
4. `terminalVoltage` solves the load characteristic of each connection.
5. `maximumArmatureCurrent` gives the breakdown point in closed form.
6. `buildBuildUpModel` creates the same build-up equation as a Simulink diagram.

### Design decisions

| Decision | Reason |
|---|---|
| Froehlich curve instead of a lookup table | Smooth, physically shaped, and gives an exact quadratic |
| Flux linkage as the state | Keeps the energy consistent when inductance changes with saturation |
| Armature current as the independent variable | The curve folds back, so one load current can have two voltages |

## Software requirements

MATLAB R2024b. Simulink is needed only for the block-diagram check.

## Installation and execution

```matlab
% from the repository root
runAllProjects(3, 2)     % project 03 of Level-2
runAllTests(3, 2)
```

## Simulation graphs

![Self-excitation and build-up](figures/01_build_up.png)
![Load characteristics](figures/02_load_characteristics.png)
![Simulink model](figures/03_simulink_model.png)

## Numerical results

| Quantity | Value |
|---|---|
| Critical field resistance at 1500 rpm | 378 Ω |
| Critical speed with 115 Ω | 458 rpm |
| No-load voltage | 247 V |
| Time to 95 % of final voltage | 0.48 s |
| Largest shunt load current | 127 A, 2.9 times rated |
| Steady short-circuit current, shunt | 5.7 A |

| Connection | No load | Full load | Regulation |
|---|---|---|---|
| Separately excited | 242.5 V | 226.6 V | 7.0 % |
| Shunt | 246.8 V | 223.7 V | 10.3 % |
| Flat compound | 248.0 V | 248.0 V | 0.0 % |
| Over-compound | 248.6 V | 256.5 V | −3.1 % |

Flat compounding needs 13.7 series turns for every 1000 shunt turns.

Full output: [`results/dc_generator_results.txt`](results/dc_generator_results.txt).

## Verification and validation

| Check | Result |
|---|---|
| Both load solutions put back into the circuit equations | Error below 1 nV |
| No-load voltage against an iterative solver | Equal to 10 digits |
| Breakdown current formula against the curve | The two solutions meet there and none exist beyond it |
| Build-up time against a direct integral of the separated equation | Within 0.01 % |
| No build-up above critical resistance, below critical speed or without residual flux | Confirmed |
| Simulink diagram against the MATLAB function | Equal; both use `ode45`, so this checks the diagram, not the integration |
| Automated tests | 9 pass |

These checks confirm that the equations are solved correctly. They do not confirm that the parameters match a particular machine.

## Limitations

- Parameters are illustrative, not measured.
- Armature reaction is linear.
- Commutation, interpoles and speed drop of the prime mover are not modelled.

## What I learned

- Saturation is necessary: without it, a self-excited generator has no stable voltage.
- A shunt generator protects itself in a steady short circuit, because its field collapses.
- A 415 Ω field circuit, 10 % above the critical value, still gives 43 V. Residual voltage makes the limit gradual, not sharp.

## Interview questions

**A shunt generator does not build up. What do you check?** Residual flux, field polarity relative to rotation, field-circuit resistance and speed. Lost residual flux is restored by briefly connecting a battery to the field (flashing).

**Why does the load characteristic of a shunt generator turn back?** As load resistance falls, terminal voltage and field current fall too. Below the knee, a small loss of field current costs a lot of voltage, so current decreases although resistance is smaller.

**Is a short circuit therefore harmless?** Only in steady state. The field flux takes time to decay, so the first current is close to $E/R_a$, many times rated.

**When is over-compounding useful?** When a long cable supplies the load. The rising terminal voltage compensates for the cable drop.

## Possible future improvements

- Fit the curve to an open-circuit test from the EEE 234 laboratory.
- Simulate a sudden short circuit.
- Add parallel operation of two generators.
