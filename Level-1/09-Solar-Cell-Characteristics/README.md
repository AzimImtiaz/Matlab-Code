# Project 09: Solar Cell I-V and P-V Characteristics

**Course:** PHY 121 (Level-1)

> **Engineering extension.** This project applies first-year semiconductor physics to a practical device. It is not a direct first-year syllabus experiment. The cell parameters are illustrative textbook values, not measurements or a datasheet.

## Project overview

This project models a silicon solar cell with the single-diode equivalent circuit. It calculates the I-V and P-V curves, finds the maximum power point, and shows the effect of irradiance, temperature and internal resistance.

## Engineering problem statement

A solar cell gives its highest power at only one voltage, and that voltage moves with sunlight and temperature. A system designer must predict this point to choose a converter and estimate output.

## Objectives

- Solve the implicit single-diode equation.
- Find short-circuit current, open-circuit voltage, maximum power and fill factor.
- Compare different irradiances and temperatures.
- Show how series and shunt resistance reduce power.

## Relevant theory

Light creates electron-hole pairs, and the p-n junction separates them to produce a photocurrent. The junction is also a diode, so part of that current is lost as voltage rises.

```text
      +-------+-------+----- Rs ----- +
      |       |       |        I ->
     Iph    diode    Rsh              V
      |       |       |
      +-------+-------+-------------- -
```

$R_s$ represents contact and material resistance. $R_{sh}$ represents leakage across the junction.

## Mathematical derivations

**Model equation.** KCL at the top node, with diode voltage $V_d = V + IR_s$ and $a = nkT/q$:

```math
I = I_{ph} - I_0\left(e^{(V+IR_s)/a} - 1\right) - \frac{V+IR_s}{R_{sh}}
```

**Reference parameters.** At $V = 0$ the diode current is negligible, so $I_{ph} = I_{sc}(1 + R_s/R_{sh})$. At $I = 0$:

```math
I_0 = \frac{I_{ph} - V_{oc}/R_{sh}}{e^{V_{oc}/a} - 1}
```

**Maximum power.** $`dP/dV = I + V\,dI/dV = 0`$, so $dI/dV = -I/V$ at the peak.

**Open-circuit voltage.** Ignoring $R_{sh}$, $V_{oc} \approx a\ln(I_{ph}/I_0)$, so it changes only logarithmically with irradiance.

## Governing equations

```math
I_{ph} = \left[I_{ph,ref} + \alpha(T - T_{ref})\right]\frac{G}{G_{ref}}, \qquad
I_0 = I_{0,ref}\left(\frac{T}{T_{ref}}\right)^3\exp\left[\frac{qE_g}{nk}\left(\frac{1}{T_{ref}} - \frac1T\right)\right]
```

```math
FF = \frac{V_{mp}I_{mp}}{V_{oc}I_{sc}}
```

## Assumptions and parameter selection

| Parameter | Value |
|---|---|
| $I_{sc}$, $V_{oc}$ at 1000 W/m², 25 °C | 9.0 A, 0.62 V |
| Ideality factor $n$ | 1.2 |
| $R_s$, $R_{sh}$ | 4 mΩ, 10 Ω |
| Temperature coefficient of $I_{sc}$ | 4.5 mA/K |
| Band gap $E_g$ | 1.12 eV, constant |

- One diode represents all recombination.
- $n$, $R_s$ and $R_{sh}$ do not change with irradiance or temperature.
- $T$ is the cell temperature, which is higher than air temperature in sunlight.

## Methodology

1. Calculate the model parameters for the chosen irradiance and temperature.
2. Solve for current at each voltage with Newton-Raphson.
3. Find $V_{oc}$ by bisection.
4. Find the maximum power point by golden-section search.
5. Repeat for other conditions.

## Software requirements

MATLAB R2024b. No toolboxes are needed.

## Installation and execution

```matlab
% from the repository root
runAllProjects(9)
runAllTests(9)
```

## Simulation graphs

![Reference curves](figures/01_reference_curves.png)
![Irradiance](figures/02_irradiance.png)
![Temperature](figures/03_temperature.png)
![Internal resistances](figures/04_parasitic_resistances.png)

## Numerical results

| Condition | $I_{sc}$ | $V_{oc}$ | $V_{mp}$ | $I_{mp}$ | $P_{mp}$ | FF |
|---|---|---|---|---|---|---|
| 1000 W/m², 25 °C | 9.000 A | 0.6200 V | 0.5005 V | 8.399 A | 4.204 W | 0.753 |
| 200 W/m², 25 °C | 1.800 A | 0.5696 V | 0.4764 V | 1.647 A | 0.785 W | 0.765 |
| 1000 W/m², 75 °C | 9.225 A | 0.5203 V | 0.3999 V | 8.367 A | 3.346 W | 0.697 |

Between 25 °C and 75 °C, $V_{oc}$ falls by 1.99 mV/K and maximum power by 0.41 %/K.

Full output: [`results/solar_cell_results.txt`](results/solar_cell_results.txt).

## Verification and validation

| Check | Expected | Actual |
|---|---|---|
| $V_{oc}$ change, 1000 to 200 W/m² | about $a\ln5$ = 0.0496 V | 0.0504 V |
| Slope at maximum power | $-I/V$ = −16.7801 | −16.7801 |
| Model equation residual | 0 | 3.1 × 10⁻¹⁴ A |
| Automated tests | 8 pass | 8 pass |

One test provides an independent curve. Choosing the diode voltage first makes the equation explicit, so current and voltage follow without iteration. The Newton-Raphson results match it within 10⁻⁹ A.

**Not validated against hardware:** these checks show that the equations are solved correctly. They do not show that the model matches a particular cell.

## Limitations

- Illustrative parameters, so absolute values do not describe a real product.
- One cell only; modules and partial shading are not included.
- The single-diode model is less accurate at low irradiance.

## What I learned

- Irradiance mainly changes current, and temperature mainly changes voltage.
- A hotter cell gives slightly more current but less power.
- An implicit equation can sometimes be made explicit by choosing a different variable.

## Possible future improvements

- Fit the parameters to a published datasheet or measured curve.
- Model cells in series, bypass diodes and partial shading.
- Add a maximum power point tracking algorithm.
