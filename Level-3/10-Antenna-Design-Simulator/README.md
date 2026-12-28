# Project 10: Antenna Design Simulator

**Course:** EEE 355 – Microwave and Antenna Engineering (Level-3 Term-I)

## Project overview

This project calculates the most important properties of antennas: pattern, directivity, gain, beamwidth, impedance, polarisation and efficiency. It covers wire dipoles, monopoles, linear and planar arrays with different excitations, and the design of a rectangular microstrip patch. All algorithms are written from the equations. Antenna Toolbox is only used as a reference.

> **Scope.** The project uses analytical models with an **assumed current distribution**. It does **not** solve Maxwell's equations. Full-wave simulation (method of moments, FEM, FDTD) is outside its scope. Where such a result is shown, it comes from Antenna Toolbox and is labelled as a reference.

## Engineering problem statement

An engineer must select an antenna before starting an expensive full-wave simulation. How long must the wire be? How many elements give the required beamwidth? How far apart may they be if the beam must scan? Which patch size belongs to 2.45 GHz? And how wrong are the simple formulas?

## Learning objectives

- Calculate directivity by integrating the radiated power.
- Explain radiation resistance, reactance and resonance of a dipole.
- Design arrays with spacing, phase and amplitude.
- Recognise and avoid grating lobes.
- Calculate polarisation loss and a radio link.
- Design a microstrip patch and know the limits of the model.

## Engineering theory

**Radiation.** Accelerated charge radiates. For thin wires the current is close to a standing sine wave with zeros at the ends. The far field is the sum of all current elements with their path differences.

**Directivity and gain.** Directivity compares the strongest direction with an isotropic source of the same radiated power. Gain also includes the losses: $`G = \eta D`$.

**Arrays.** The total field is the element pattern multiplied by the array factor. The progressive phase steers the beam. The amplitude taper exchanges beamwidth for side lobes. A spacing which is too large creates grating lobes, which are copies of the main beam.

**Polarisation.** The electric field vector draws a line, a circle or an ellipse. An antenna receives only the matching part.

**Patch.** A patch is a half-wave resonator. Two radiating edges act as slots. The fringing fields make it electrically longer than it is.

## Mathematical derivations

**Dipole field.** With $`I(z)=I_m\sin[k(l/2-|z|)]`$ the integral over all elements gives

```math
E_\theta = j\frac{\eta I_m e^{-jkr}}{2\pi r}F(\theta),\qquad F(\theta)=\frac{\cos\left(\frac{kl}{2}\cos\theta\right)-\cos\frac{kl}{2}}{\sin\theta}
```

**Radiation resistance** follows from $`P=\frac12 I_m^2R_r`$:

```math
R_r=\frac{\eta}{4\pi^2}\oint F^2\,d\Omega
```

This integral has a closed form with the sine and cosine integrals Si and Ci, which the project also implements. Both ways agree to 10⁻⁸.

**Uniform array.** The geometric series of $`N`$ equal contributions with phase step $`\psi=kd\cos\theta+\beta`$ is

```math
|AF|=\left|\frac{\sin(N\psi/2)}{N\sin(\psi/2)}\right|
```

**Grating lobes.** The next maximum lies at $`\psi=\pm2\pi`$. It is outside real space if $`d/\lambda<1/(1+|\cos\theta_0|)`$.

**Chebyshev taper.** The polynomial $`T_{N-1}(z_0\cos\frac{\psi}{2})`$ has equal ripples. Its zeros are known, so the amplitudes are the coefficients of $`\prod(z-e^{j\psi_k})`$, with $`z_0=\cosh\left[\frac{1}{N-1}\cosh^{-1}R\right]`$ and $`R`$ the side-lobe ratio.

**Array directivity.** Because $`\frac{1}{4\pi}\oint e^{jx\cos\theta}d\Omega=\frac{\sin x}{x}`$, the radiated power of an array is an exact double sum.

## Governing equations

```math
D=\frac{4\pi U_{max}}{\oint U\,d\Omega},\qquad P_r=P_tG_tG_r\left(\frac{\lambda}{4\pi R}\right)^2 PLF
```

```math
W=\frac{c}{2f}\sqrt{\frac{2}{\varepsilon_r+1}},\qquad L=\frac{c}{2f\sqrt{\varepsilon_{eff}}}-2\Delta L,\qquad R_{in}(y_0)=R_{edge}\cos^2\frac{\pi y_0}{L}
```

## Variables and SI units

| Symbol | Meaning | Unit |
|---|---|---|
| $`\theta`$, $`\varphi`$ | Angle from the wire or array axis, azimuth | rad in the code, ° in figures |
| $`k=2\pi/\lambda`$ | Wavenumber | rad/m |
| $`l`$, $`a`$, $`d`$ | Length, wire radius, element spacing | wavelengths (functions), m (patch) |
| $`\beta`$ | Progressive phase | rad |
| $`U`$ | Radiation intensity (relative) | 1 |
| $`D`$, $`G`$ | Directivity, gain | 1, dBi |
| $`R_r`$, $`Z`$ | Radiation resistance, impedance | Ω |
| $`W`$, $`L`$, $`h`$, $`\Delta L`$ | Patch width, length, substrate height, extension | m |

## Assumptions and parameter selection

- Sinusoidal current on thin wires. Default radius 0.001 λ.
- Array elements are isotropic, except in the planar array (cos θ elements over a reflector).
- The basic array analysis has no mutual coupling. Section 7 of the main script calculates the coupling separately.
- Ground planes are infinite and perfectly conducting.
- Copper with 5.8·10⁷ S/m. The patch model has no loss.
- $`\eta_0 = 376.73`$ Ω. Many books use 120π = 376.99 Ω and get 73.13 Ω instead of 73.08 Ω for the half-wave dipole.

## System architecture

```mermaid
flowchart LR
  G["gaussNodes"] --> SI["sinCosIntegral"] --> Z["dipoleImpedance<br/>mutualImpedance"]
  G --> D["directivity"]
  F["dipoleField"] --> D
  A["arrayWeights"] --> AF["arrayFactor"] --> D
  AF --> B["beamProperties"]
  AF --> PL["planarField"] --> D
  P["patchDesign"] --> D
  Z --> W["wireLoss"]
  POL["polarisation<br/>polarisationLoss"] --> FR["friis"]
  D --> DR["drawPolar, draw3d"]
```

## Implementation methodology

1. Patterns are functions of angle, so the same `directivity` function works for every antenna.
2. The integration uses Gauss points in $`\cos\theta`$. This is exact for polynomials and needs few points.
3. Impedances use the closed form (induced EMF method) with my own Si and Ci functions.
4. `patchReference` runs a slow method-of-moments simulation with Antenna Toolbox. Its output is stored in `results/`, so the main script stays fast.

| Design decision | Reason |
|---|---|
| Lengths in wavelengths | One result is valid for all frequencies |
| Zeros of the Chebyshev polynomial | Works for every N without the table of coefficients |
| Stored reference with the script that produced it | Fast, and still reproducible |

## Software requirements

MATLAB R2024b. Antenna Toolbox and Signal Processing Toolbox are optional and only used for comparison.

## Installation and execution

```matlab
% from the repository root
runAllProjects(10, 3)     % project 10 of Level-3
runAllTests(10, 3)
```

Own design (`src` on the path): `p = patchDesign(5.8e9, 2.2, 0.787e-3)`.

## Simulation figures

![Dipole patterns](figures/01_dipole_patterns.png)
![Dipole length](figures/02_dipole_length.png)
![Uniform arrays](figures/03_uniform_arrays.png)
![Scanning and end-fire](figures/04_scanning_endfire.png)
![Tapers](figures/05_tapers.png)
![3D patterns](figures/06_patterns_3d.png)
![Coupling, polarisation, link](figures/07_coupling_polarisation_link.png)
![Patch](figures/08_patch.png)

## Numerical results

**Dipoles** (wire radius 0.001 λ)

| Length | Feed impedance (Ω) | Directivity | HPBW |
|---|---|---|---|
| 0.10 λ | 2.0 − j1070 | 1.505 (1.78 dBi) | 89.5° |
| 0.50 λ | 73.1 + j42.5 | 1.641 (2.15 dBi) | 78.1° |
| 1.25 λ | 213 − j483 | 3.283 (5.16 dBi) | 32.6° |
| λ/4 monopole on ground | 36.5 + j21.3 | 3.282 (5.16 dBi) | – |

Resonance is at 0.4775 λ with 64.0 Ω.

**Comparison with the method of moments (Antenna Toolbox)**

| Length | This project (Ω) | Toolbox (Ω) | Directivity (dBi) |
|---|---|---|---|
| 0.40 λ | 39.9 − j141.4 | 40.9 − j138.0 | 2.00 / 1.99 |
| 0.47 λ | 61.2 − j14.0 | 68.2 − j13.5 | 2.10 / 2.09 |
| 0.50 λ | 73.1 + j42.5 | 84.9 + j43.2 | 2.15 / 2.15 |
| 0.70 λ | 254 + j561 | 426 + j526 | 2.60 / 2.63 |

**Ten elements, spacing λ/2**

| Excitation | Directivity | HPBW | Side lobe |
|---|---|---|---|
| Uniform | 10.00 | 10.2° | −13.0 dB |
| Chebyshev 20 dB | 9.62 | 11.2° | −20.0 dB |
| Chebyshev 30 dB | 8.47 | 13.0° | −30.0 dB |
| Binomial | 5.39 | 20.2° | none |

End-fire with d = 0.25 λ: D = 10.0 (ordinary), 17.8 (Hansen-Woodyard, side lobe −9.1 dB).

**Patch designs**

| Design | W | L | Edge resistance | Inset for 50 Ω | Directivity |
|---|---|---|---|---|---|
| 2.45 GHz, εr = 2.2, 1.588 mm | 48.4 mm | 40.5 mm | 245 Ω | 14.2 mm | 7.2 dBi |
| 2.45 GHz, FR4, 1.6 mm | 37.2 mm | 28.8 mm | 321 Ω | 10.7 mm | 6.1 dBi |

Full output: [`results/antenna_results.txt`](results/antenna_results.txt).

## Result interpretation

- **The pattern is easy, the impedance is difficult.** Directivity agrees with the full-wave reference within 0.04 dB. The resistance is 10 % too small at 0.47 λ and 40 % too small at 0.7 λ, because the real current differs from the assumed sine near the feed.
- **Small antennas are inefficient, not undirective.** A dipole of 0.01 λ has D = 1.5. At 1 GHz only 31 % of the power is radiated (radius 0.0001 λ), and the reactance of thousands of ohms is even harder to match.
- **The best broadside spacing for ten elements is 0.92 λ** with D = 16.7. At 1.0 λ grating lobes reduce it to 10.0.
- **Scanning needs a smaller spacing.** For 30° from the axis the limit is 0.536 λ. If the second lobe must stay 3 dB below the main beam, only 0.514 λ is allowed.
- **Coupling makes equal elements unequal.** Five equal dipoles have driving resistances from 50 to 64 Ω, so equal sources do not give equal currents (0.94 to 1.10).
- **Two antennas tilted by 45° are crossed** if they face each other and both are tilted to their own right. The calculated loss factor is 0.
- **The patch formula is a starting point.** The stored method-of-moments run gives the resonance at 2.386 GHz, 2.6 % below the design value. The bandwidth is only about 1.5 %, so the length must be corrected after a full-wave simulation or a measurement.

## Verification and validation

| Check | Reference | Result |
|---|---|---|
| Si, Ci | Abramowitz and Stegun | Within 10⁻¹¹ |
| Radiation resistance | Integration of the pattern | Within 10⁻⁸ |
| Half-wave dipole | 73.13 + j42.54 Ω (with η = 120π) | Within 0.01 Ω |
| Mutual impedance | Radiated power of the pair | Within 10⁻⁸ |
| Array directivity | Numerical integration | Within 2·10⁻⁴ |
| Chebyshev weights | `chebwin` | Within 10⁻¹⁰ |
| Chebyshev weights | Balanis, Example 6.9 | Within 1 % (the book rounds $`z_0`$) |
| Binomial array, N = 10 | Balanis, Example 6.8: 5.392 | Equal |
| 16 × 16 array | $`4\pi A/\lambda^2`$ | Within 5 % |
| Patch at 10 GHz | Balanis, Examples 14.1 and 14.2 | Dimensions within 0.015 mm, resistance within 1 % |
| Automated tests | | 22 pass |

## Limitations

- No full-wave solution: no feed details, finite ground planes, surface waves or thick wires.
- The dipole formula cannot be used near a length of one wavelength, where the assumed feed current is zero.
- The array patterns assume equal element patterns. Edge elements of a real array differ.
- The bandwidth formula of the patch is a rule for thin substrates.
- The stored patch reference uses one mesh and a ground plane of twice the patch size. Its own convergence was not studied, so it is a comparison and not an exact solution.

## What I learned

- Directivity is only an integral. A good integration method makes every antenna simple.
- An assumption can be excellent for one result and poor for another.
- Spacing, phase and amplitude solve three different problems.
- Textbook numbers can contain rounding. A second independent check is necessary.

## Interview questions

**What is the difference between gain and directivity?** Gain includes the losses of the antenna, directivity describes only the shape of the pattern.

**Why is a resonant dipole shorter than half a wavelength?** The exact half-wave dipole is inductive (+42.5 Ω). About 5 % less length removes this reactance.

**What is a grating lobe?** A second main beam. It appears when the phase difference between neighbours reaches 360° in another real direction.

**Why does a patch have a small bandwidth?** It is a resonator with a high quality factor, because the substrate is thin and stores much energy.

**When is the Friis equation valid?** In free space and in the far field, at distances larger than $`2D^2/\lambda`$.

## Future development

- Write a small method-of-moments solver for wires.
- Add Yagi-Uda antennas with the mutual impedance matrix.
- Optimise the array weights for a given pattern.
