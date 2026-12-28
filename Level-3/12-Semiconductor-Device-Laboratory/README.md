# Project 12: Semiconductor Device Laboratory

**Course:** EEE 369 – Semiconductor Device Theory (Level-3 Term-II)

## Project overview

This project builds semiconductor devices from their physics. It starts with the carrier density of a crystal and continues with the pn junction, the bipolar transistor and the MOSFET. It then adds heterostructures (HBT and resonant tunnelling diode) and optical devices (LED, photodiode, solar cell). Device curves are calculated from doping, dimensions and temperature.

## Engineering problem statement

A data sheet gives a threshold voltage of 0.34 V, a current gain of 700 or a storage time. Where do these numbers come from, and how do they change with doping, thickness and temperature? A designer who knows this can predict what happens at 125 °C or in a smaller technology.

## Learning objectives

- Calculate the Fermi level and carrier densities from charge neutrality.
- Draw band diagrams and compare them with a numerical solution.
- Explain diode current, capacitance, breakdown and reverse recovery.
- Calculate the gain of a BJT and the threshold voltage of a MOSFET from the layers.
- Explain how band-gap engineering helps the HBT and the RTD.
- Relate band gap, wavelength and efficiency of optical devices.

## Engineering theory

**Carriers.** The Fermi level follows from the condition that the crystal is neutral. A doped semiconductor has three temperature ranges: freeze-out, extrinsic and intrinsic.

**Transport.** Carriers drift in a field and diffuse from high to low density. Both effects are related by the Einstein relation $`D=\mu kT/q`$.

**pn junction.** Diffusion of carriers leaves fixed charge behind. Its field stops further diffusion. A forward voltage lowers this barrier and the current grows exponentially.

**BJT.** Electrons from the emitter cross a thin base. The gain depends on how few holes flow back and how few electrons recombine.

**MOSFET.** The gate voltage bends the bands at the surface. If the surface is as strongly n-type as the substrate is p-type, a channel exists.

**HBT.** An emitter with a larger band gap blocks the holes. The base can then be doped heavily without losing gain.

**RTD.** Between two thin barriers an electron has discrete levels. Electrons with this energy tunnel with a probability near 1. A higher voltage moves the level away and the current falls.

**Optical devices.** A direct band gap $`E_g`$ gives light near $`\lambda=1.24\,\mu m/E_g`$. In detectors and solar cells only photons above the band gap are absorbed.

## Mathematical derivations

**Built-in voltage.** In equilibrium the total current is zero, so $`qn\mu E=-qD\,dn/dx`$. Integration from the p side ($`n=n_i^2/N_A`$) to the n side ($`n=N_D`$) gives

```math
V_{bi}=\frac{kT}{q}\ln\frac{N_AN_D}{n_i^2},\qquad W=\sqrt{\frac{2\varepsilon}{q}\left(\frac1{N_A}+\frac1{N_D}\right)(V_{bi}-V)}
```

**Diode law.** The minority density at the edge rises by $`e^{qV/kT}`$ and decays over the diffusion length:

```math
I_s=qAn_i^2\left(\frac{D_n}{L_nN_A}+\frac{D_p}{L_pN_D}\right)
```

**Storage time.** The diffusion equation $`\partial p/\partial t=D\,\partial^2p/\partial x^2-p/\tau`$ with a reversed current has the solution (Kingston)

```math
\operatorname{erf}\sqrt{t_s/\tau}=\frac{I_F}{I_F+I_R}
```

**Threshold voltage.** At a surface potential of $`2\varphi_F`$ the depletion charge is $`\sqrt{2q\varepsilon N_A2\varphi_F}`$, so

```math
V_{th}=V_{FB}+2\varphi_F+\gamma\sqrt{2\varphi_F+V_{SB}},\qquad \gamma=\frac{\sqrt{2q\varepsilon N_A}}{C_{ox}}
```

**Tunnelling.** $`\psi`$ and $`\psi'/m`$ are continuous at each step. With the "admittance" $`Y=k/m`$ this is the same recursion as for transmission lines (Project 11), and $`T=1-|r|^2`$.

## Governing equations

```math
n+N_A^-=p+N_D^+,\qquad n=N_cF_{1/2}\left(\frac{E_F-E_c}{kT}\right),\qquad \frac{d^2\varphi}{dx^2}=-\frac{q}{\varepsilon}(p-n+N_D-N_A)
```

```math
I_C=I_s\left(e^{V_{BE}/V_t}-e^{V_{BC}/V_t}\right)\left(1-\frac{V_{BC}}{V_A}\right)-\frac{I_s}{\beta_R}\left(e^{V_{BC}/V_t}-1\right)
```

```math
I_D=K\left[(V_{GS}-V_{th})V_{DS}-\tfrac12V_{DS}^2\right],\qquad J_{RTD}=\frac{qm^*kT}{2\pi^2\hbar^3}\int T(E)\ln\frac{1+e^{(E_F-E)/kT}}{1+e^{(E_F-E-qV)/kT}}\,dE
```

## Variables and SI units

The code uses SI units (m⁻³, m, m²/Vs). Printed tables and figures use cm⁻³ and cm²/Vs, because this is the custom in the literature.

| Symbol | Meaning | Unit in the code |
|---|---|---|
| $`N_A`$, $`N_D`$, $`n`$, $`p`$, $`n_i`$ | Doping and carrier densities | m⁻³ |
| $`E_g`$, $`E_c`$, $`E_v`$, $`E_F`$ | Energies | eV |
| $`\mu`$, $`D`$ | Mobility, diffusion coefficient | m²/Vs, m²/s |
| $`\tau`$, $`L`$ | Lifetime, diffusion length | s, m |
| $`W`$, $`\varepsilon`$ | Depletion width, permittivity | m, F/m |
| $`\beta_F`$, $`\alpha_F`$, $`V_A`$ | Current gains, Early voltage | 1, V |
| $`V_{th}`$, $`\gamma`$, $`C_{ox}`$ | Threshold voltage, body factor, oxide capacitance | V, V^½, F/m² |
| $`T(E)`$ | Transmission probability | 1 |

## Assumptions and parameter selection

- Band gaps follow Varshni, silicon mobility follows Arora, silicon absorption follows Green (2008).
- Abrupt junctions with constant doping. The lifetime is 1 µs unless stated.
- Shockley theory assumes low injection. No series resistance, except in the solar cell.
- Breakdown voltage is Sze's empirical formula for abrupt junctions.
- The BJT has no band-gap narrowing. Its gain of 710 is therefore too high for an emitter doping of 10¹⁹ cm⁻³.
- MOSFET: long channel, n⁺ polysilicon gate, constant mobility.
- Heterojunction: Anderson's rule with electron affinities.
- RTD: coherent tunnelling, one effective mass, linear voltage drop, no space charge.
- LED: ideal spectrum of a direct semiconductor. Solar limit: 6000 K black body scaled to 1000 W/m².

## System architecture

```mermaid
flowchart TD
  M["material, constants"] --> F["fermiLevel<br/>fermiHalf"]
  M --> J["pnJunction"]
  MU["mobility"] --> J
  J --> P["pnPoisson<br/>numerical check"]
  J --> RR["reverseRecovery"]
  MU --> G["bjtGummel"] --> E["ebersMoll"] --> O["bjtOutput: CB, CE, CC"]
  M --> MO["mosParameters"] --> I["mosCurrent"]
  M --> H["heteroJunction"]
  T["transmission"] --> R["rtdCurrent"]
  M --> S["solarCell, detailedBalance"]
  L["ledSpectrum, photodiode"]
```

## Implementation methodology

1. Charge neutrality is solved by bisection, because the function falls monotonically. It cannot fail.
2. Poisson's equation is solved with finite differences and Newton's method. The start value is the depletion approximation.
3. Reverse recovery solves the diffusion equation with an implicit method. The boundary condition changes from fixed current to fixed density when the storage time ends.
4. BJT curves with constant input current have a closed form, so no iteration is needed.
5. The drain current exists in two models: the square law, and the EKV model for all regions.

| Design decision | Reason |
|---|---|
| Fermi-Dirac integral in place of the Boltzmann factor | Correct for heavy doping |
| Junction voltage as parameter for the solar cell | Series resistance without solving an equation |
| Layers in place of a given β | The effect of doping and thickness becomes visible |

## Software requirements

MATLAB R2024b. No toolbox is needed.

## Installation and execution

```matlab
% from the repository root
runAllProjects(12, 3)     % project 12 of Level-3
runAllTests(12, 3)
```

Own device (`src` on the path):

```matlab
m = mosParameters(5e22, 8e-9, 20e-6, 1e-6);   % Na in m^-3, sizes in m
m.Vth(0)
```

## Simulation figures

![Carriers](figures/01_carriers.png)
![Transport](figures/02_transport.png)
![pn junction](figures/03_pn_junction.png)
![Diode](figures/04_diode.png)
![Bipolar transistor](figures/05_bjt.png)
![MOSFET](figures/06_mosfet.png)
![Heterostructures](figures/07_heterostructures.png)
![Optoelectronics](figures/08_optoelectronics.png)
![Solar cell](figures/09_solar_cell.png)

## Numerical results

**Materials at 300 K**

| Material | Band gap | $`n_i`$ |
|---|---|---|
| Ge | 0.663 eV | 2.1·10¹³ cm⁻³ |
| Si | 1.125 eV | 9.9·10⁹ cm⁻³ |
| GaAs | 1.422 eV | 2.0·10⁶ cm⁻³ |

**Junction, $`N_A=10^{17}`$, $`N_D=10^{16}`$ cm⁻³:** $`V_{bi}`$ = 0.774 V, width 0.332 µm at 0 V and 0.906 µm at −5 V. Peak field at 0 V: 46.7 kV/cm (depletion approximation), 45.3 kV/cm (Poisson).

**Diode, 1 mm²:** saturation current 6.0·10⁻¹⁴ A at 300 K. The voltage at 1 mA changes by −2.21 mV/K.

**Reverse recovery (times in lifetimes)**

| $`I_R/I_F`$ | Storage, simulated | Kingston formula | Simple charge control |
|---|---|---|---|
| 0.5 | 0.468 | 0.468 | 1.099 |
| 1 | 0.228 | 0.228 | 0.693 |
| 3 | 0.051 | 0.051 | 0.288 |

**Transistors**

| Quantity | Value |
|---|---|
| BJT: $`\beta_F`$, $`\beta_R`$, Early voltage | 710, 1.15, 41 V |
| MOSFET: $`V_{th}`$ at $`V_{SB}`$ = 0 / 2 V | 0.337 V / 0.743 V |
| MOSFET: subthreshold swing | 76.7 mV/decade |
| Base doping 10¹⁹ cm⁻³: β with $`\Delta E_g`$ = 0 / 0.1 / 0.2 eV | 8 / 387 / 13 900 |
| RTD: resonance, peak-to-valley ratio at 77 K / 300 K | 88.6 meV, 17.6 / 6.6 |

**Optical devices**

| Quantity | Value |
|---|---|
| GaAs LED: peak, width | 863 nm, 27 nm |
| Photodiode, 20 µm, at 850 nm | 0.54 A/W |
| Solar cell at 25 °C / 75 °C | 18.6 % / 14.6 % |
| Limit of one junction (6000 K black body) | 30.6 % at 1.32 eV |

Full output: [`results/semiconductor_results.txt`](results/semiconductor_results.txt).

## Result interpretation

- **The depletion approximation is good.** The peak field differs by 3 % at 0 V and by 0.5 % at −5 V. The error comes from the soft edges of the depletion layer.
- **At low voltage a silicon diode is not ideal.** Recombination in the depletion layer dominates up to about 0.4 V and gives an ideality factor near 2.
- **A stronger reverse current shortens the storage time.** The simple charge-control formula gives a value that is two to six times too large, because it ignores the shape of the stored charge.
- **Gain and base resistance are in conflict in a normal BJT.** A base doping of 10¹⁹ cm⁻³ reduces β to 8. A band-gap difference of only 0.1 eV restores it to 387.
- **The two transistors use temperature differently.** MOSFET current rises with temperature near the threshold and falls at high gate voltage. The BJT needs 2 mV less per kelvin for the same current.
- **The valley current of the RTD rises strongly with temperature**, because hot electrons use the second level and pass over the barriers. This is why the ratio falls from 17.6 to 6.6.
- **Heat costs a solar cell 0.42 % of its power per kelvin.** The reason is the voltage (−2.2 mV/K). The current even rises slightly.

## Verification and validation

| Check | Reference | Result |
|---|---|---|
| $`n_i`$ of silicon at 300 K | 9.65·10⁹ cm⁻³ (Altermatt 2003) | Within 2.5 % |
| Fermi-Dirac integral | $`F_{1/2}(0)`$ = 0.765147, `integral` | Within 10⁻⁶ |
| Poisson solution | Total charge zero, $`np=n_i^2`$, field with $`2kT/q`$ correction | Within 1 % |
| Capacitance | $`dQ/dV`$ of the depletion charge | Within 10⁻⁶ |
| Storage time | Kingston formula | Within 0.004 τ |
| Transport model of the BJT | Original Ebers-Moll equations | Within 10⁻⁹ |
| Threshold voltage | Exact charge from Poisson's equation | Within 2 mV |
| Tunnelling through one barrier | Analytical formula | Within 10⁻⁹ |
| RTD resonance | Level of the finite quantum well | Within 2 meV |
| Fill factor | Green's formula | Within 0.001 |
| Detailed balance | Published limit near 31 % at 1.3 eV | 30.6 % at 1.32 eV |
| Automated tests | | 20 pass |

## Limitations

- One-dimensional models. Real transistors have current crowding, short-channel effects and velocity saturation.
- The gain of the BJT is optimistic (no band-gap narrowing, no surface recombination).
- The HBT table uses silicon mobilities and only shows the effect of the band gap. It does not describe a real AlGaAs/GaAs transistor.
- Anderson's rule gives $`\Delta E_c`$ = 0.33 eV. Measurements on AlGaAs/GaAs give about 60–65 % of the band-gap difference, which is 0.22–0.24 eV here.
- The RTD ratio is too high. Scattering, which is not included, increases the valley current in real devices.
- Real LED spectra are wider, and blue and green LEDs use quantum wells with strong internal fields.
- The solar limit uses a black body. With the AM1.5 spectrum the known limit is about 33.7 % at 1.34 eV.

## What I learned

- Most device formulas come from three ideas: neutrality, Poisson's equation and diffusion.
- A numerical solution shows how good the famous approximations are.
- Temperature enters mainly through $`n_i`$, and $`n_i`$ is exponential.
- The same mathematics describes waves on a cable and electrons in a crystal.

## Interview questions

**Why does the threshold voltage rise with the substrate voltage?** The depletion layer becomes wider, so the gate must balance more fixed charge.

**What limits the subthreshold swing?** The Boltzmann distribution. The best value at 300 K is 60 mV/decade. The depletion capacitance makes it larger.

**What is the Early effect?** A higher collector voltage widens the depletion layer into the base. The base becomes thinner and the current rises.

**Why is silicon a poor light emitter?** Its band gap is indirect, so a photon needs the help of a lattice vibration.

**Why does a diode conduct for a short time in reverse?** Stored minority carriers near the junction must first be removed.

## Future development

- Solve drift, diffusion and Poisson together (Scharfetter-Gummel).
- Add short-channel effects to the MOSFET.
- Use quantum levels to model a quantum-well LED.
