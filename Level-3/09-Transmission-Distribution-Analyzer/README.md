# Project 09: Transmission and Distribution Analyzer

**Course:** EEE 357 – Transmission and Distribution of Electrical Power (Level-3 Term-I)

## Project overview

This project follows electrical energy from the transmission line to the consumer. It calculates line parameters from the geometry, compares the short, medium and long line models, and studies voltage control and compensation. It then solves distributors and a published 33-bus feeder. The last part covers the mechanics: sag, tension and insulator strings.

> **Scope.** These are simplified educational models: balanced phases, steady state, one line at a time. They are **not** utility-grade models. Planning software also treats unbalance, earth return, protection, transients and measured network data.

## Engineering problem statement

A 230 kV line must deliver 120 MW over 250 km. Which line model is accurate enough? How far does the voltage fall under load, and how far does it rise at night? Which compensation solves the problem? And how much must the conductor sag so that it survives ice and wind but keeps its distance to the ground on a hot day?

## Learning objectives

- Calculate R, L and C from conductor data and phase positions.
- Use ABCD matrices to combine lines, capacitors and transformers.
- Explain the Ferranti effect, natural load and transfer limit.
- Compare shunt, series, SVC and STATCOM compensation.
- Solve radial, ring and meshed distribution networks.
- Calculate sag and tension for different weather.

## Engineering theory

**Line parameters.** Inductance depends on the ratio of phase distance to conductor radius. Bundled conductors act like one thick conductor: less inductance, more capacitance, less corona.

**Line models.** A short line is only a series impedance. A medium line adds its capacitance in one or two lumps (T or π). A long line needs the wave equations.

**Reactive power.** An unloaded line produces reactive power and its voltage rises (Ferranti effect). A heavily loaded line consumes reactive power and its voltage falls. At the natural load both are equal.

**Compensation.** A shunt capacitor supplies reactive power near the load. A series capacitor cancels a part of the line reactance. An SVC behaves at its limit like a fixed capacitor, so its current falls with the voltage. A STATCOM keeps its full current.

**Distribution.** A radial feeder is simple but its far end has a low voltage. A second supply or a ring lowers both voltage drop and loss.

**Mechanics.** A conductor hangs as a catenary. Heat makes it longer and increases the sag. Cold and ice increase the tension.

## Mathematical derivations

**Long line.** From $`dV/dx = zI`$ and $`dI/dx = yV`$ follows $`V'' = zyV`$, so with $`\gamma=\sqrt{zy}`$ and $`Z_c=\sqrt{z/y}`$

```math
\begin{bmatrix}V_s\\I_s\end{bmatrix}=
\begin{bmatrix}\cosh\gamma l & Z_c\sinh\gamma l\\ \frac{1}{Z_c}\sinh\gamma l & \cosh\gamma l\end{bmatrix}
\begin{bmatrix}V_r\\I_r\end{bmatrix},\qquad AD-BC=\cosh^2-\sinh^2=1
```

**Ferranti effect.** With $`I_r=0`$ the ratio is $`V_r/V_s = 1/|\cosh\gamma l| \approx 1/\cos\beta l > 1`$.

**Receiving voltage for a given load.** With $`I_r=(S/V_r)^*`$, $`|V_s|^2=|AV_r+BI_r|^2`$ gives a quadratic equation in $`|V_r|^2`$:

```math
|A|^2|V_r|^4+\left(2\,\mathrm{Re}\{A^*BS^*\}-|V_s|^2\right)|V_r|^2+|B|^2|S|^2=0
```

If the discriminant is negative, the line cannot deliver this power.

**Uniformly loaded distributor.** With load $`i`$ per metre and loop resistance $`r`$, feeding at one end gives the drop $`\int_0^l r\,i(l-x)dx = irl^2/2`$. Feeding at both ends reduces it to $`irl^2/8`$.

**Change of state.** The unstressed length stays the same. Elastic and thermal elongation must therefore equal the change of the parabola length $`l+w^2l^3/(24H^2)`$:

```math
H_2^2\left(H_2 - H_1 + EA\alpha\Delta T + \frac{EA\,w_1^2l^2}{24H_1^2}\right)=\frac{EA\,w_2^2l^2}{24}
```

**Insulator string.** Kirchhoff's current law at each pin gives $`V_{n+1}=V_n+k\sum_{j\le n}V_j`$ with $`k=C_{earth}/C`$. For three discs the voltages are $`1 : (1+k) : (1+3k+k^2)`$.

## Governing equations

```math
L=\frac{\mu_0}{2\pi}\ln\frac{GMD}{GMR_L},\qquad C=\frac{2\pi\varepsilon_0}{\ln(GMD/GMR_C)},\qquad
P_{SIL}=\frac{V^2}{\sqrt{L/C}}
```

```math
\text{Regulation}=\frac{|V_s/A|-|V_r|}{|V_r|},\qquad \text{sag}=\frac{H}{w}\left(\cosh\frac{wl}{2H}-1\right)\approx\frac{wl^2}{8H}
```

## Variables and SI units

| Symbol | Meaning | Unit |
|---|---|---|
| $`z`$, $`y`$ | Series impedance, shunt admittance per length | Ω/m, S/m |
| $`l`$ | Line length or span | m |
| $`A, B, C, D`$ | Line constants | 1, Ω, S, 1 |
| $`V_s`$, $`V_r`$ | Sending and receiving voltage | V |
| $`S=P+jQ`$ | Load | VA |
| $`Z_c`$, $`\gamma`$ | Characteristic impedance, propagation constant | Ω, 1/m |
| $`H`$, $`w`$ | Horizontal tension, load per length | N, N/m |
| $`E`$, $`A`$, $`\alpha`$ | Modulus, area, thermal expansion (change of state) | Pa, m², 1/K |

## Assumptions and parameter selection

- Conductor: ACSR Drake with typical catalogue data. Phases 8 m apart, 15 m high, fully transposed.
- The series impedance does not include earth return or ground wires. Leakage conductance is zero by default.
- Skin effect uses the formula of a solid round wire.
- Loads are balanced and draw constant power.
- The feeder data are from Baran and Wu (1989), the 33-bus test system.
- The costs in the HVDC comparison are **assumed round numbers**. They show the method and are not market prices.
- The daily load curve of the tap changer is synthetic. Ice, wind and clearance values are examples and not a national standard.

## System architecture

```mermaid
flowchart TD
  G["conductorData + geometry"] --> P["lineParameters"]
  P --> M["lineMatrix: short, pi, T, long"]
  E["element: series, shunt, transformer"] --> M
  M --> S["sendingEnd, receivingVoltage, lineProfile"]
  S --> C["compensation, SVC, STATCOM, tap changer"]
  F["feeder33"] --> R["radialFlow<br/>backward/forward sweep"]
  F --> Y["meshedFlow<br/>admittance matrix"]
  D["distributor"]
  G --> W["conductorLoad, changeOfState, sagTension"]
  I["insulatorString"]
```

## Implementation methodology

1. Every line element is a 2×2 matrix. A compensated line is a product of matrices.
2. The radial load flow builds the tree from the list of closed switches. Load currents are summed towards the source, then voltages are updated towards the ends.
3. The meshed load flow uses the bus admittance matrix and therefore also solves rings. It checks the radial method.
4. The distributor is solved exactly with moments. No grid is needed.
5. The conductor volume table is computed from power, loss and section and not copied from a book.

| Design decision | Reason |
|---|---|
| Quadratic equation for the receiving voltage | Exact, and it also shows the transfer limit |
| Published 33-bus feeder | Results can be compared with the literature |
| Two load flow methods | They share no solution step |

## Software requirements

MATLAB R2024b. No toolbox is needed.

## Installation and execution

```matlab
% from the repository root
runAllProjects(9, 3)      % project 09 of Level-3
runAllTests(9, 3)
```

Example with other data (`src` on the path):

```matlab
p = lineParameters(conductorData(), [0 20; 9 20; 18 20], 50, 'bundle', 2);
r = sendingEnd(lineMatrix(p.z, p.y, 300e3), 400e3, 500e6, 0.95)
```

## Simulation figures

![Line parameters](figures/01_line_parameters.png)
![Line models](figures/02_line_models.png)
![Profiles and limits](figures/03_profiles_and_limits.png)
![Compensation](figures/04_compensation.png)
![Tap changer](figures/05_tap_changer.png)
![Distributors](figures/06_distributors.png)
![33-bus feeder](figures/07_feeder.png)
![Conductor volume and HVDC](figures/08_economy.png)
![Sag and tension](figures/09_sag_tension.png)
![Insulators](figures/10_insulators.png)

## Numerical results

**Line parameters, 230 kV, 50 Hz**

| Conductors per phase | R (Ω/km) | L (mH/km) | C (nF/km) | Natural load (MW) |
|---|---|---|---|---|
| 1 | 0.0797 | 1.358 | 8.46 | 132 |
| 2 | 0.0399 | 0.990 | 11.49 | 180 |
| 4 | 0.0199 | 0.788 | 14.31 | 225 |

**250 km line with 120 MW at the receiving end (230 kV)**

| Power factor | Sending voltage | Regulation | Efficiency |
|---|---|---|---|
| 0.8 lagging | 277.6 kV | 25.1 % | 94.3 % |
| 0.9 lagging | 263.8 kV | 18.9 % | 95.3 % |
| 1.0 | 238.8 kV | 7.6 % | 95.7 % |
| 0.9 leading | 214.4 kV | −3.4 % | 94.2 % |

The short model exceeds 1 % error from 140 km, the π model from 420 km. An open 250 km line shows +3.65 %, a 600 km line +24.5 %.

**Compensation, 120 MW, pf 0.9 lagging, sending voltage 230 kV**

| Compensation | Receiving voltage | Loss | Largest load |
|---|---|---|---|
| none | 179.9 kV | 10.0 MW | 144 MW |
| shunt capacitor 50 Mvar | 210.1 kV | 6.4 MW | 158 MW |
| series capacitor 40 % | 201.9 kV | 7.9 MW | 216 MW |
| both | 217.1 kV | 6.0 MW | 229 MW |

**33-bus feeder**

| Case | Loss | Lowest voltage |
|---|---|---|
| Radial | 202.68 kW | 0.9131 p.u. (bus 18) |
| Capacitors at 14, 24, 30 | 133.49 kW | 0.9355 p.u. |
| Reconfigured (switches 7, 9, 14, 32, 37 open) | 139.55 kW | 0.9378 p.u. |
| Reconfigured + capacitors | 93.86 kW | 0.9521 p.u. |
| All switches closed | 123.29 kW | 0.9533 p.u. |

**Mechanics, 350 m span**

| State | Horizontal tension | Sag | Share of strength |
|---|---|---|---|
| 15 °C, still air | 28.0 kN | 8.73 m | 20.1 % |
| 75 °C, still air | 22.3 kN | 11.00 m | 16.0 % |
| −5 °C, 12 mm ice, 200 Pa wind | 50.9 kN | 9.42 m | 36.6 % |

A string of 14 discs has an efficiency of 26.4 %, with a guard ring 33.3 %.

Full output: [`results/transmission_results.txt`](results/transmission_results.txt).

## Result interpretation

- **Shunt and series capacitors have different strengths.** The shunt capacitor gives the higher voltage and lower loss at 120 MW. The series capacitor raises the largest load much more, from 144 to 216 MW.
- **Without compensation this line is close to its limit.** 120 MW at pf 0.9 is 83 % of the largest possible load, and the receiving voltage is only 180 kV. A real system would not be operated like this.
- **The same line needs opposite help by day and night:** 79 Mvar capacitive at 120 MW, and an 18 Mvar reactor at no load.
- **The STATCOM is better at low voltage.** At a system voltage of 0.80 p.u. it holds 0.925 p.u., the SVC 0.914 p.u. At 1.20 p.u. the SVC is slightly better, because its inductive current grows with the voltage.
- **Changing switches costs almost nothing but saves 31 % of the feeder loss.** This is as much as 1.85 Mvar of capacitors.
- **Losses grow faster than the square of the load.** From 100 % to 160 % load they grow 2.84 times and not 2.56 times, because the voltage also falls.
- **The hottest day decides the tower height, the icy day the tower strength.**
- **More discs do not help in proportion.** From 8 to 14 discs the line-side disc still carries 27 % of the voltage.

## Verification and validation

| Check | Reference | Result |
|---|---|---|
| Reactance and capacitance of Drake at 60 Hz | Grainger and Stevenson, Examples 4.4 and 5.2 | 0.788 Ω/mile, 8.847 pF/m |
| Capacitance with earth | Potential coefficient matrix | Within 10⁻⁹ |
| Long line | 400 π sections in series | Within 10⁻⁵ |
| $`AD-BC`$ | 1 | Within 10⁻¹² |
| 33-bus loss and lowest voltage | Published 202.7 kW, 0.9131 p.u. | 202.68 kW, 0.9131 p.u. |
| Reconfigured feeder | Published 139.55 kW | 139.55 kW |
| Radial sweep | Admittance matrix method | Voltages within 10⁻⁸ p.u. |
| Distributor | 3000-node resistor network | Within 10⁻⁵ V |
| Conductor volumes | Textbook table | Equal |
| Change of state | Catenary length equation | Within 1 % |
| Three-disc string | 1 : 1.1 : 1.31 | Equal |
| Automated tests | | 18 pass |

## Limitations

- Balanced steady state only. Unbalance, faults, switching and protection are not included.
- Corona is only checked with Peek's onset formula. Its losses are not calculated.
- The insulator model has equal capacitances for all discs. Real strings, especially long ones, share the voltage better or worse depending on the tower.
- The state equation uses a constant modulus. Creep of the conductor over the years increases the sag further.
- SVC and STATCOM are steady-state characteristics without converters, control dynamics or harmonics.
- The capacitor positions are chosen by hand and not optimised.
- The HVDC break-even distance (402 km) depends completely on the assumed costs.

## What I learned

- Voltage is controlled mainly by reactive power, not by active power.
- A load flow without a solution is not always a program error. The line may simply be unable to deliver the power.
- The simplest model with known limits is better than the most complex one.
- Electrical and mechanical design of a line cannot be separated.

## Interview questions

**Why does the voltage of an unloaded line rise?** The charging current is capacitive. It flows through the line inductance and produces a voltage that adds to the receiving voltage.

**What is the surge impedance loading?** The load at which the line produces as much reactive power as it consumes. Without losses the voltage is then the same everywhere.

**Why are conductors bundled?** They reduce the field strength at the surface and so corona. They also reduce the inductance and raise the transfer capability.

**Why does HVDC pay only over long distances?** The converter stations are expensive but the line is cheaper and has no reactive power. The saving grows with the distance.

**What is string efficiency?** The string voltage divided by the number of discs times the voltage of the line-side disc. Earth capacitances make the sharing unequal.

## Future development

- Add unbalanced three-phase load flow with earth return (Carson).
- Search for the best switch positions automatically.
- Add fault calculation on the same feeder.
