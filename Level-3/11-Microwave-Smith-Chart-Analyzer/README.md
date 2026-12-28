# Project 11: Microwave and Smith Chart Analyzer

**Course:** EEE 355 – Microwave and Antenna Engineering (Level-3 Term-I)

## Project overview

This project analyses transmission lines at microwave frequencies. It calculates the constants of real coaxial and microstrip lines, reflection, standing waves and input impedance. It draws its own Smith chart and designs matching networks: quarter-wave transformers, single stubs, double stubs and L-sections. A bounce diagram shows the same reflections in the time domain.

## Engineering problem statement

An antenna has an impedance of 60 − j80 Ω, the cable has 50 Ω. A part of the power returns to the transmitter. How much? How can the load be matched with only pieces of line, and over which bandwidth does this work? And can a VSWR measurement at the transmitter be trusted?

## Learning objectives

- Derive line behaviour from R, L, G and C per metre.
- Use reflection coefficient, VSWR and return loss.
- Read and draw impedance and admittance Smith charts.
- Design and compare matching networks.
- Explain the effect of line loss and of steps in time.

## Engineering theory

**Transmission line.** If a line is not short compared with the wavelength, voltage and current are waves. A wave sees the characteristic impedance $`Z_0`$. At a different load a part is reflected.

**Smith chart.** It shows the complex reflection coefficient inside the unit circle. The curved grid gives the impedance at every point. Movement along a lossless line is a rotation, a half wavelength is one full turn.

**Matching.** A lossless network transforms the load to $`Z_0`$, so all power is absorbed. The match is exact at one frequency only. The bandwidth depends on the network.

**Loss.** Conductors lose power by the skin effect ($`\propto\sqrt f`$), dielectrics in proportion to $`f`$.

## Mathematical derivations

**Telegrapher's equations.** From $`dV/dz=-(R+j\omega L)I`$ and $`dI/dz=-(G+j\omega C)V`$:

```math
\gamma=\sqrt{(R+j\omega L)(G+j\omega C)},\qquad Z_0=\sqrt{\frac{R+j\omega L}{G+j\omega C}}
```

**Input impedance.** With $`\Gamma_L=\frac{Z_L-Z_0}{Z_L+Z_0}`$ and the waves $`V=V^+(e^{\gamma l}+\Gamma_Le^{-\gamma l})`$

```math
Z_{in}=Z_0\frac{Z_L+Z_0\tanh\gamma l}{Z_0+Z_L\tanh\gamma l}
```

For $`l=\lambda/4`$ this becomes $`Z_{in}=Z_1^2/Z_L`$, so $`Z_1=\sqrt{Z_0R_L}`$ matches a real load.

**Single stub.** The normalised load admittance $`y=g+jb`$ at the distance $`d`$, with $`t=\tan\beta d`$, is $`\frac{y+jt}{1+jyt}`$. Its real part must be 1:

```math
(g^2+b^2-g)\,t^2-2b\,t+(1-g)=0
```

The two solutions give two distances. The stub removes the remaining susceptance.

**Multi-section transformer.** For small steps $`\Gamma\approx\sum\Gamma_ne^{-2jn\theta}`$. The binomial coefficients put all zeros at $`f_0`$. The Chebyshev design spreads the zeros and gives equal ripples.

**Total loss of a mismatched line** with matched loss $`A`$ in dB:

```math
A_{total}=A+10\log_{10}\frac{1-|\Gamma_L|^210^{-A/5}}{1-|\Gamma_L|^2}
```

## Governing equations

```math
VSWR=\frac{1+|\Gamma|}{1-|\Gamma|},\qquad RL=-20\log_{10}|\Gamma|,\qquad P_L=P^+(1-|\Gamma|^2)
```

```math
C_{coax}=\frac{2\pi\varepsilon}{\ln(b/a)},\quad L=\frac{\mu_0}{2\pi}\ln\frac ba,\quad R=\frac{R_s}{2\pi}\left(\frac1a+\frac1b\right),\quad G=\omega C\tan\delta
```

## Variables and SI units

| Symbol | Meaning | Unit |
|---|---|---|
| R, L, G, C | Line constants per length | Ω/m, H/m, S/m, F/m |
| $`Z_0`$, $`Z_L`$, $`Z_{in}`$ | Characteristic, load and input impedance | Ω |
| $`\gamma=\alpha+j\beta`$ | Propagation constant | 1/m |
| $`\Gamma`$ | Reflection coefficient | 1 |
| $`d`$, $`l`$ | Distance to the stub, stub length | wavelengths |
| $`R_s`$ | Surface resistance | Ω |
| $`\tan\delta`$ | Loss tangent | 1 |

## Assumptions and parameter selection

- TEM or quasi-TEM waves only. Waveguide modes are not included.
- Coax: 0.46 mm and 1.49 mm radius, PTFE. These are the dimensions of a common semi-rigid cable.
- Microstrip: closed-form quasi-static equations (Hammerstad). Dispersion and radiation are neglected.
- Matching networks use lossless lines, ideal open and short circuits, and no junction effects.
- The example load 60 − j80 Ω is a series R-C at 2 GHz (Pozar, Example 5.2).

## System architecture

```mermaid
flowchart LR
  LC["lineConstants<br/>coax, microstrip"] --> IN["inputImpedance"]
  MW["microstripWidth"] --> LC
  IN --> R["reflection"] --> SM["drawSmith"]
  IN --> SW["standingWave"]
  Q["quarterWave"] --> IN
  S1["singleStub<br/>stubReflection"] --> IN
  S2["doubleStub"]
  L["lMatch"]
  A["scattering"]
  B["bounce"]
```

## Implementation methodology

1. `inputImpedance` is the central function. It accepts complex $`\gamma l`$ and loads of 0 and ∞.
2. The Smith chart grid is calculated by transforming lines of constant r and x. No toolbox plot is used.
3. A series stub is the same mathematics as a shunt stub with impedance in place of admittance, so one function solves both.
4. Every matching design is checked by calculating the reflection of the complete network again.

| Design decision | Reason |
|---|---|
| Lengths in wavelengths | Same form as on the Smith chart |
| Return both solutions of each design | The better bandwidth can be selected |
| 200 random loads in the tests | Special cases of the quadratic equation are found |

## Software requirements

MATLAB R2024b. RF Toolbox is optional and only used in one test.

## Installation and execution

```matlab
% from the repository root
runAllProjects(11, 3)     % project 11 of Level-3
runAllTests(11, 3)
```

Own load (`src` on the path):

```matlab
s = singleStub(30 + 45i, 50, 'shunt')     % both solutions in wavelengths
```

## Simulation figures

![Line constants](figures/01_line_constants.png)
![Standing waves](figures/02_standing_waves.png)
![Smith chart](figures/03_smith_chart.png)
![Quarter-wave transformers](figures/04_quarter_wave.png)
![Single stub](figures/05_single_stub.png)
![Loss and transients](figures/06_loss_and_transients.png)

## Numerical results

**Lines**

| Line | Z0 at 1 GHz | Loss at 1 GHz | Loss at 10 GHz |
|---|---|---|---|
| Coax, εr = 2.08 | 48.86 Ω | 0.385 dB/m | 1.575 dB/m |
| Microstrip, εr = 3.66, 1.121 mm wide | 50.00 Ω | 1.829 dB/m | 9.542 dB/m |

**Loads on 50 Ω**

| Load (Ω) | \|Γ\| | VSWR | Return loss | Power absorbed |
|---|---|---|---|---|
| 50 | 0 | 1.00 | ∞ | 100 % |
| 100 | 0.333 | 2.00 | 9.54 dB | 88.9 % |
| 100 + j50 | 0.447 | 2.62 | 6.99 dB | 80.0 % |
| 30 − j40 | 0.500 | 3.00 | 6.02 dB | 75.0 % |
| 0 or ∞ | 1 | ∞ | 0 dB | 0 % |

**Transformers, 100 Ω to 50 Ω, |Γ| ≤ 0.05**

| Design | Bandwidth, theory | Bandwidth, exact calculation |
|---|---|---|
| 1 section, 70.71 Ω | 18.1 % | 18.0 % |
| 2 sections, binomial | 49.6 % | 49.0 % |
| 3 sections, binomial | 70.3 % | 69.6 % |
| 3 sections, Chebyshev | 100.6 % | 100.0 % |

**Shunt stub for 60 − j80 Ω, bandwidth for |Γ| < 0.2**

| Solution | Distance d | Stub | Bandwidth |
|---|---|---|---|
| 1 | 0.259 λ | open, 0.155 λ | 8.8 % |
| 1 | 0.259 λ | shorted, 0.405 λ | 6.0 % |
| 2 | 0.110 λ | open, 0.345 λ | 10.2 % |
| 2 | 0.110 λ | shorted, 0.095 λ | 19.6 % |

Full output: [`results/microwave_results.txt`](results/microwave_results.txt).

## Result interpretation

- **All four stub designs are perfect at 2 GHz, but not equal.** The shortest one has more than three times the bandwidth of the longest. Every extra wavelength makes the phase change faster with frequency.
- **A VSWR of 2 looks bad but loses only 11 % of the power.** The voltage peak and the effect on the transmitter are often the larger problem.
- **A lossy cable hides a bad antenna.** With 10 dB of loss, a load with VSWR 3 shows only 1.11 at the input. The VSWR must be measured at the antenna, or the loss must be included.
- **More sections give more bandwidth, and Chebyshev gives the most.** The price is a ripple of 0.05 in the whole band.
- **A double stub cannot match every load.** With λ/8 spacing the normalised conductance must stay below 2. A 10 Ω load has 5.
- **The step response shows the same reflections.** With an open end the load voltage first jumps to 6.67 V from a 5 V source and then rings down.

## Verification and validation

| Check | Reference | Result |
|---|---|---|
| Coax impedance, loss, wavelength | Closed-form high-frequency equations | Within 0.1 % |
| Microstrip on alumina | Pozar, Example 3.7 | 50 Ω within 0.6 Ω, εeff 6.665 within 0.02 |
| Input impedance | Reflection coefficient method | Within 10⁻¹⁴ |
| Transformers | Pozar, Examples 5.5, 5.6, 5.7 | Impedances within 0.1 Ω |
| Shunt and series stubs | Pozar, Examples 5.2, 5.3 | Lengths within 0.0015 λ |
| Stub designs for 200 random loads | \|Γ\| of the complete network | Below 10⁻⁹ |
| Double stub, L-section | ABCD matrices | Below 10⁻¹² |
| Reflection, S-parameters | RF Toolbox | Within 10⁻¹³ |
| Bounce diagram | DC solution after long time | Within 10⁻⁶ V |
| Automated tests | | 15 pass |

One test found a real error: the first version of `microstripWidth` returned a width that gave 86 Ω instead of 50 Ω.

## Limitations

- No waveguides, couplers or active devices.
- The microstrip equations are static. At high frequency the effective permittivity rises (dispersion), and bends and junctions add reactance.
- The skin-effect formula is not valid at low frequency, where the skin depth is larger than the conductor. Surface roughness is ignored, so measured losses are higher.
- Ideal stubs. A real open end radiates and is slightly longer than its geometry.
- The bounce diagram is for lossless lines and resistive loads.

## What I learned

- The Smith chart is only a picture of one simple equation, but it makes the design visible.
- An exact match at one frequency says nothing about the bandwidth.
- Always recalculate the finished network. This is a simple and strong test.
- Where the measurement is made is as important as the measurement.

## Interview questions

**What is VSWR?** The ratio of the largest to the smallest voltage on the line. It is 1 for a match and infinite for total reflection.

**Why are shunt stubs often shorted in coaxial lines?** A shorted end does not radiate. In microstrip an open end is easier, because no hole through the board is needed.

**What does a half-wave line do?** Without loss, the input impedance equals the load impedance, independent of $`Z_0`$.

**Why is 50 Ω common?** It is a compromise. In air-filled coax the lowest loss is near 77 Ω and the highest power near 30 Ω.

**What happens at the centre of the Smith chart?** The impedance equals $`Z_0`$ and nothing is reflected.

## Future development

- Add rectangular waveguides.
- Read measured Touchstone files and draw them on the chart.
- Optimise a matching network for the largest bandwidth.
