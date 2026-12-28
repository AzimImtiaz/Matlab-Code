# Project 12: Transformer Design Optimiser

**Course:** EEE 240 (Level-2)

## Project overview

This project designs a 25 kVA, 11 kV / 240 V, 50 Hz distribution transformer from a blank page. It calculates core, windings, losses, impedance, tank and cost for millions of possible designs and finds two of them: the cheapest to **buy** and the cheapest to **own** for 20 years.

It closes the Level-2 collection. The leakage field is checked with the solver of [Project 07](../07-Electrostatic-Field-Solver), and the performance with the transformer model of [Project 02](../02-Single-Phase-Transformer).

## Engineering problem statement

A distribution transformer is connected all day for decades. Its core loss never stops, so a cheap transformer can be an expensive one. The designer must choose core size, turns, conductor size and window height together, because every choice changes the others.

## Objectives

- Derive the design equations and connect them in one model.
- Find the best design by a complete search, not by a starting guess.
- Compare the lowest price with the lowest lifetime cost.
- Verify leakage reactance with a field solution.
- Test how sensitive the result is to uncertain assumptions.

## Relevant theory

**Volts per turn.** This one number links the core and the windings. More volts per turn means more steel and less copper.

**Loading.** Flux density decides core loss and noise. Current density decides copper loss and heating. Both reduce material when they are high.

**Stepped core.** Round coils need the least copper, but steel sheets are flat. A core made of steps fills the circle better.

**Leakage reactance.** It depends on the space between the windings. Too little gives high fault currents, and too much gives poor regulation. Standards therefore prescribe the impedance.

**Value of losses.** One watt that is always present costs 8.76 kWh per year. The present value over the life of the transformer turns watts into money.

## Mathematical derivations

**Output equation.** With $V = 4.44fBA_iN$ and total copper section $A_{cu} = 2NI/J$ in the window:

```math
S = 2.22\,f\,B\,J\,A_i\,A_{cu}
```

The power depends on the *product* of steel and copper sections. Many combinations give the same rating, so an optimum exists.

**Best stepped core.** With corners at angles $\theta_i$ on a circle of diameter $d$, the area is

```math
A = d^2\sum_{i=1}^{n}\cos\theta_i(\sin\theta_i - \sin\theta_{i-1})
```

Setting the derivative for each angle to zero gives

```math
\cos2\theta_i + \sin\theta_i\sin\theta_{i-1} - \cos\theta_{i+1}\cos\theta_i = 0
```

**Leakage reactance.** Between the windings the field is $H = NI/H_c$. Inside each winding it rises or falls linearly, and the integral of its square gives one third. For two limbs in series with half of the turns on each:

```math
X = 2\cdot2\pi f\,\mu_0\left(\frac{N_1}{2}\right)^2\frac{l_{mt}}{H_c}\,k_R\left(a + \frac{b_L + b_H}{3}\right)
```

The Rogowski factor $k_R$ corrects for the field that spreads at the ends.

**Value of losses.** For interest rate $i$, $n$ years and energy price $c$:

```math
A = 8.76\,c\,\frac{1-(1+i)^{-n}}{i}, \qquad B = A\,\lambda\,p^2
```

$p$ is peak load divided by rating, and $\lambda$ is the loss factor. $A$ belongs to the no-load loss and $B$ to the load loss.

## Governing equations

Goal and limits:

```math
\min\; C_{price} + A\,P_0 + B\,P_k
```

```math
B \le 1.7\ \mathrm{T}, \qquad J \le 4\ \mathrm{A/mm^2}, \qquad 3.6\,\% \le Z \le 4.4\,\%
```

## Assumptions and parameter selection

| Group | Values |
|---|---|
| Core steel | Grain-oriented, 0.89 W/kg at 1.5 T, exponent 2.84, 20 % extra for the finished core |
| Copper | $2.1\times10^{-8}$ Ω m at 75 °C, 8 % extra loss |
| Copper share of winding section | 0.65 low voltage, 0.35 high voltage |
| Clearances | 12 mm between windings, 35 mm to the yoke |
| Prices with labour | Copper 12, core 4 USD/kg, tank 40 USD/m² |
| Energy | 0.10 USD/kWh, 20 years, 8 % interest |
| Load | Peak 80 % of rating, loss factor 0.3 |
| Cooling | 45 K rise, 12.5 W/(m² K) for a wall, 8.8 for tubes |

These are typical values that I assumed, not data of a manufacturer. All are in one file, `designSpec.m`. The prices only show the method; section 4 of the results shows how much they matter.

## Methodology

1. `designSpec` holds all requirements, materials and prices.
2. `steppedCore` finds the best core section.
3. `evaluateDesign` calculates any number of designs at once.
4. `lossValues` gives the value of losses.
5. `optimiseDesign` searches core size, turns, both current densities and window height.
6. `leakageField` solves the field between the windings.
7. `performance` and `drawDesign` give efficiency, regulation and a scale drawing.

### Design decisions

| Decision | Reason |
|---|---|
| Complete search over 4.6 million designs | Turns are whole numbers and limits are sharp, so gradient methods can stop at a wrong point. The search takes about two seconds |
| Core in 5 mm steps, even number of turns | The result can be built |
| Fine search only around the best design | Accuracy without a larger grid |
| Field solver of Project 07 for a magnetic field | The vector potential obeys the same equation with $1/\mu_0$ instead of $\varepsilon$ and current instead of charge |

## Software requirements

MATLAB R2024b, no toolboxes. The project uses files of Level-2 Projects 02 and 07.

## Installation and execution

```matlab
% from the repository root
runAllProjects(12, 2)     % project 12 of Level-2
runAllTests(12, 2)
```

## Simulation graphs

![Design drawing](figures/01_design_drawing.png)
![Search](figures/02_search.png)
![Leakage field](figures/03_leakage_field.png)
![Performance](figures/04_performance.png)

## Numerical results

**Two designs for the same rating**

| | Lowest price | Lowest lifetime cost |
|---|---|---|
| Core circle | 105 mm | 125 mm |
| Turns | 4126 / 90 | 3850 / 84 |
| Flux density | 1.70 T | 1.28 T |
| Current density, low / high voltage | 4.00 / 4.00 A/mm² | 2.38 / 2.17 A/mm² |
| Copper | 19.6 kg | 39.1 kg |
| Core steel | 62 kg | 101 kg |
| No-load loss | 94 W | 69 W |
| Load loss | 793 W | 503 W |
| Impedance | 4.39 % | 4.00 % |
| Efficiency at half load | 97.71 % | 98.46 % |
| Cooling tubes | 0.56 m² | None |
| Price | 553 USD | 932 USD |
| Price and losses, 20 years | 2673 USD | 2358 USD |

The cheap design lies at the limits of flux density, current density and impedance. The other design costs 379 USD more and saves 315 USD in total over its life.

**Energy price**

| USD/kWh | Price | Flux density | Efficiency at half load |
|---|---|---|---|
| 0.02 | 556 USD | 1.70 T | 97.73 % |
| 0.10 | 932 USD | 1.28 T | 98.46 % |
| 0.20 | 1408 USD | 1.00 T | 98.83 % |
| 0.40 | 2097 USD | 0.79 T | 99.09 % |

For comparison, the United States require 98.95 % at half load for this rating [1]. With my materials, that level pays for itself only at about 0.3 USD/kWh. The rule is for 60 Hz, and manufacturers use better steel, so the comparison is only a guide.

**Wrong assumptions.** If energy costs 0.15 instead of 0.10 USD/kWh, the chosen design costs only 2.1 % more than the best one for that price. For the prices of copper and steel the penalty is about 1 %. The optimum is flat, so exact prices are not critical.

Full output: [`results/transformer_design_results.txt`](results/transformer_design_results.txt).

## Verification and validation

| Check | Result |
|---|---|
| Core section with 1 and 2 steps against exact values $2/\pi$ and $2(\sqrt5-1)/\pi$ | $10^{-10}$ |
| Core section with 3, 4, 10 and 11 steps against design tables | Within 0.0005 |
| Two million random designs with continuous sizes | None is more than 0.2 % cheaper to own than the result |
| Leakage inductance: formula with $k_R$ against the field solver | 1.1 % higher |
| The same without end effects | Within 0.2 % |
| Copper loss from volume and current density | $10^{-12}$ relative |
| Efficiency and regulation against the model of Project 02 | $10^{-9}$ relative |
| Automated tests | 8 pass |

These checks show that the equations are solved correctly. They do not show that a built transformer would have these losses, because the material data are assumed.

## Limitations

- Winding layers, wire gauges and insulation between layers are represented only by a copper share.
- Heating is calculated for the tank wall only. The hottest point of the winding is not known.
- Mechanical forces during a short circuit, noise and inrush current are not checked. A low flux density helps with the last two.
- Very low flux densities at high energy prices would in practice be replaced by better steel.

## What I learned

- The cheapest product and the best product are different designs, and the value of losses decides between them.
- A flat optimum is good news. It allows standard sizes at almost no cost.
- A solver written for one field can solve another, if the equation is the same.

## Interview questions

**Why not use the highest flux density that the steel allows?** Core loss rises with almost the third power of flux density, and it is present all the time.

**Why is the low-voltage winding inside?** It needs less insulation to the core, which is grounded.

**Why is impedance limited from both sides?** Low impedance gives high fault current. High impedance gives a large voltage drop, and transformers in parallel would share the load badly.

**Why is the no-load loss worth five times more than the load loss?** It is present for 8760 hours at full value. The load loss changes with the square of the load. Here the factor is $1/(0.8^2\times0.3) = 5.2$.

**Where is the maximum of the efficiency?** At the load where both losses are equal: $\sqrt{69/503} = 0.37$ of the rating. This fits a transformer that is lightly loaded most of the day.

## Possible future improvements

- Add wire gauges and layer insulation.
- Add amorphous steel as a second material.
- Extend to three phases.

## References

1. United States Department of Energy, *Energy Conservation Standards for Distribution Transformers*, final rule, 78 FR 23336, 18 April 2013 (10 CFR 431.196). https://www.govinfo.gov/content/pkg/FR-2013-04-18/html/2013-08712.htm
