# Project 03: Solar PV MPPT and Power Conversion System

**Course:** EEE 361 – Power Electronics, solar energy conversion (Level-3 Term-II)

## Project overview

This project models a photovoltaic string, a boost converter and three maximum power point trackers (MPPT). The module parameters are fitted to a published data sheet. The trackers run in the same system under changing irradiance, temperature and partial shading, and their energy yield is measured.

The conventional methods are perturb and observe (P&O) and incremental conductance. The third is a particle swarm search, which can find the global maximum of a shaded string. A Simulink model of the P&O system is the independent check.

## Engineering problem statement

A PV module delivers its full power at only one voltage, and this voltage moves with irradiance and temperature. If some modules are shaded, the power curve has several maxima. How should the converter be controlled so that as little energy as possible is lost, and is a more complex algorithm worth it?

## Learning objectives

- Fit the single-diode model to data-sheet values.
- Explain how bypass diodes create several power peaks.
- Relate the duty cycle of a boost converter to the PV operating point.
- Derive and implement three MPPT algorithms.
- Measure tracking speed, oscillation and energy yield, including the cases where an algorithm fails.

## Engineering theory

**PV module.** Light creates a photocurrent proportional to irradiance. The cell is also a diode, which takes more of this current as the voltage rises. The product of voltage and current therefore has a maximum. Heat increases the saturation current and lowers the voltage.

**Boost converter as a variable load.** With a constant bus voltage, the PV voltage is set by the duty cycle: $`V_{pv} \approx (1-D)V_{bus}`$. A larger $`D`$ lowers the PV voltage.

**P&O** changes the duty cycle by one step and keeps the direction as long as the power rises. It never stops, so it oscillates around the maximum.

**Incremental conductance** uses $`dP/dV = I + V\,dI/dV`$. At the maximum this is zero, so $`dI/dV = -I/V`$. The tracker can recognise the maximum and stay there.

**Partial shading.** All modules in a string carry the same current. A shaded module cannot carry the current of the others, and its bypass diode takes over. This gives one power peak for each irradiance level.

**Particle swarm.** Several duty cycles are tested one after another. Each then moves towards its own best result and the common best result. This compares distant points and so does not stop at the first peak.

## Mathematical derivations

**Parameter fit.** The model has five unknowns: $`I_{ph}, I_0, R_s, R_{sh}`$ and the ideality factor $`n`$, which is set to 1.3. With $`V_d = V + IR_s`$ and $`a = nN_skT/q`$, the three data-sheet points give

```math
I = I_{ph} - I_0\left(e^{V_d/a}-1\right) - \frac{V_d}{R_{sh}}
\quad\text{at}\quad (0,I_{sc}),\ (V_{oc},0),\ (V_{mp},I_{mp})
```

For a chosen $`R_s`$ these are *linear* in $`I_{ph}`$, $`I_0`$ and $`1/R_{sh}`$. The remaining condition $`dP/dV = 0`$ at $`V_{mp}`$ fixes $`R_s`$. A problem with four nonlinear equations becomes a search for one number.

**Slope at the operating point.** With $`g = \frac{I_0}{a}e^{V_d/a} + \frac1{R_{sh}}`$,

```math
\frac{dI}{dV} = -\frac{g}{1+gR_s}
```

**Temperature.** $`I_0(T)`$ is chosen so that $`V_{oc}(T) = V_{oc,ref} + K_v\Delta T`$ holds exactly.

**Swarm update** for particle $`j`$ with random numbers $`r_1, r_2`$ between 0 and 1:

```math
u_j \leftarrow 0.4u_j + 1.2r_1(D_{best,j}-D_j) + 1.6r_2(D_{best}-D_j), \qquad D_j \leftarrow D_j + u_j
```

## Governing equations

```math
C\frac{dv}{dt} = i_{pv}(v) - i_L, \qquad L\frac{di_L}{dt} = v - (r_L + DR_{on})i_L - (1-D)(V_{bus}+V_d)
```

```math
\eta_{MPPT} = \frac{\int p\,dt}{\int P_{max}\,dt}
```

## Variables and SI units

| Symbol | Meaning | Value |
|---|---|---|
| $`I_{sc}`$, $`V_{oc}`$ | Short-circuit current, open-circuit voltage | 8.21 A, 32.9 V |
| $`I_{mp}`$, $`V_{mp}`$ | Maximum power point | 7.61 A, 26.3 V |
| $`K_i`$, $`K_v`$ | Temperature coefficients | 3.2 mA/K, −123 mV/K |
| $`V_{bus}`$ | DC bus | 200 V |
| $`L`$, $`C`$ | Inductor, input capacitor | 2 mH, 47 µF |
| $`f_{sw}`$, $`T_s`$, $`\Delta D`$ | Switching frequency, tracker period, duty step | 20 kHz, 20 ms, 0.01 |
| $`G`$, $`T`$ | Irradiance, cell temperature | W/m², K |

## Assumptions and parameter selection

- The module is a Kyocera KC200GT. Data and ideality factor are taken from Villalva, Gazoli and Filho, *IEEE Trans. Power Electronics* 24 (2009), 1198–1208.
- Four modules form one string (800 W). Converter values and shading patterns are my own assumptions.
- $`R_s`$ and $`R_{sh}`$ do not change with temperature or irradiance.
- An inverter keeps the bus at 200 V.
- Tracking uses the averaged converter model, which is valid for continuous inductor current.
- Voltage and current sensors have a 2.5 ms filter but no noise or offset.

## System architecture

```mermaid
flowchart LR
  G["irradianceProfile<br/>G(t), T(t)"] --> PV["stringCurve<br/>module model, bypass diodes"]
  PV -->|"v, i"| C["averaged boost converter"]
  C --> F["measurement filter"]
  F --> T["trackPerturb / trackIncremental / trackSwarm"]
  T -->|"duty cycle D"| C
  C --> B["200 V bus"]
```

## Implementation methodology

1. `fitModule` finds the parameters; `moduleAt` moves them to other conditions.
2. `pvCurrent` and `pvVoltage` solve the implicit equation in both directions with Newton's method.
3. `stringCurve` adds the module voltages at equal current and stores the curve for fast lookup.
4. `simulateSwitching` resolves every PWM period and justifies the averaged model used in `simulateTracking`.
5. The trackers are separate functions with the same interface, so all of them run in the same system.
6. `trackingMetrics` measures settling time, power ripple and energy.

| Design decision | Reason |
|---|---|
| Tracker period of 20 ms | The converter must settle before the power is compared |
| Swarm changes to P&O at the end | P&O follows slow changes at no search cost |
| New swarm search after a 10 % power change | Shading changes the power suddenly; a slow ramp does not start a search |
| Fixed random seed | Every run gives the same result |

## Software requirements

MATLAB R2024b. Simulink is needed only for the cross-check, which is skipped if missing.

## Installation and execution

```matlab
% from the repository root
runAllProjects(3, 3)      % project 03 of Level-3
runAllTests(3, 3)
```

## Simulation figures

![Module curves](figures/01_module_curves.png)
![Partial shading](figures/02_partial_shading.png)
![Switching waveforms](figures/03_switching.png)
![Irradiance steps](figures/04_irradiance_steps.png)
![Irradiance ramp](figures/05_irradiance_ramp.png)
![Temperature](figures/06_temperature.png)
![Shading during operation](figures/07_shading.png)
![Random patterns](figures/08_random_patterns.png)
![Simulink check](figures/09_simulink_check.png)
![Simulink model](figures/10_simulink_model.png)

## Numerical results

**Module fit:** $`R_s`$ = 0.231 Ω, $`R_{sh}`$ = 597 Ω, maximum power 200.14 W. From 25 °C to 50 °C the power falls from 200.1 W to 175.7 W.

**Energy yield relative to the available energy**, including the start from open circuit:

| Tracker | Irradiance steps | Ramp | Temperature | Shading |
|---|---|---|---|---|
| P&O | 91.6 % | 96.6 % | 95.2 % | 67.6 % |
| Incremental conductance | 91.6 % | 96.3 % | 95.3 % | 67.6 % |
| Particle swarm + P&O | 89.6 % | 97.2 % | 95.3 % | 90.7 % |

**Speed and steady state**

| Case | Quantity | P&O | Incremental conductance | Swarm + P&O |
|---|---|---|---|---|
| Start, 1000 W/m² | Settling time | 0.32 s | 0.32 s | 0.64 s |
| 1000 → 400 W/m² | Settling time | within one period | within one period | 0.92 s |
| Uniform, 1000 W/m² | Final power | 99.9 % | 99.8 % | 99.9 % |
| Partial shading | Final power | 46.9 % | 46.9 % | 99.5 % |
| 24 random patterns | Mean final power | 85.5 % | 85.5 % | 99.4 % |
| 24 random patterns | Within 2 % of the maximum | 10 | 10 | 23 |

Full output: [`results/solar_mppt_results.txt`](results/solar_mppt_results.txt).

## Result interpretation

- **P&O and incremental conductance perform almost equally.** With the same step size they use the same information, the sign of $`dP/dV`$. The often claimed advantage of incremental conductance does not appear in this system.
- **Both conventional methods can lose half the power under shading.** In the example they stop at 183 W, while 391 W is available. In 14 of 24 random patterns they missed the global maximum by more than 2 %.
- **The swarm is not better in general.** Without shading it wastes energy on searching: 89.6 % against 91.6 % for the irradiance steps. It pays off only where partial shading is common.
- **Irradiance steps are easy, the start is hard.** The voltage of the maximum hardly changes with irradiance, so the duty cycle is already nearly right. From open circuit the fixed step needs 0.32 s.

## Verification and validation

| Check | Result |
|---|---|
| Fitted curve at the three data-sheet points | Within 10⁻⁸ A |
| $`R_s`$ against Villalva et al. (0.221 Ω) | 4 % higher |
| Implicit solver against `fzero` | Within 10⁻⁹ A |
| Uniform string against four times one module | Within 10⁻⁵ |
| Averaged against switching model, mean voltage and current | 107.34 V and 7.434 A in both |
| Converter power balance | Within 10⁻⁵ |
| P&O energy over 2 s against Simulink | 0.001 % |
| Automated tests | 19 pass |

$`R_{sh}`$ differs more from the published 415 Ω, because that method matches the peak power and not the slope at the peak. The shunt current is below 0.1 A, so the effect on the curve is small.

**Two faults found by testing.** At power-up the string is at open circuit, where neither voltage nor current changes.

1. Incremental conductance read $`dV = dI = 0`$ as "maximum reached" and never started.
2. P&O decided on rounding errors of 10⁻¹². It started by luck in MATLAB and later in Simulink, which made the two models differ by 13 % in energy.

Both trackers now raise the duty cycle until current flows.

## Limitations

- Trackers were compared in simulation only, with ideal sensors. Real sensor noise can mislead P&O and incremental conductance.
- The averaged model is not valid in discontinuous conduction, that is, at very low current near open circuit.
- The swarm changes the operating voltage strongly during a search. A real inverter would see these power dips.
- The results hold for this step size and tracker period. Other settings change the ranking of small differences.
- The random patterns are uniform random numbers, not measured shading.

## What I learned

- A clever choice of unknowns can turn a nonlinear fit into linear equations and one scalar search.
- "Maximum found" and "nothing is happening" can look the same to an algorithm.
- A more advanced algorithm needs a situation that justifies it. The average over all conditions decides, not the best case.
- When two simulations disagree, comparing them step by step is faster than guessing.

## Interview questions

**Why does the voltage fall with temperature?** The saturation current grows exponentially with temperature. The diode then takes the photocurrent already at a lower voltage.

**Why can P&O move in the wrong direction when clouds pass?** If irradiance rises between two samples, power rises whatever the step was. The algorithm takes this as confirmation of its last step.

**Why is a boost converter used here?** The string voltage (about 105 V) is below the bus voltage. The boost inductor also draws a continuous current from the string, so a small input capacitor is enough.

**What does a bypass diode do?** It carries the string current past a shaded module. Without it, the shaded cells would be driven into reverse and heat up.

**How would you choose the tracker period?** It must be longer than the settling time of the converter and its filter. Otherwise the power is compared before the last step has taken effect.

## Future development

- Add sensor noise and compare the trackers again.
- Use a variable step size: large far from the maximum and small near it.
- Test with measured irradiance data from Chattogram.
