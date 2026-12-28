# Project 07: Electromagnetic Field Visualization

**Courses:** EEE 111 – Electrical Circuits-I and MATH-125 (Level-1)

## Project overview

This project calculates and draws the electric field of point charges and the magnetic field of a wire and a solenoid. The results are checked with Gauss's law, Ampere's law and exact formulas.

## Engineering problem statement

Fields cannot be seen, yet they determine how capacitors, inductors, cables and sensors behave. The task is to turn the field equations into accurate pictures and show how quickly fields weaken with distance.

## Objectives

- Apply superposition to several charge arrangements.
- Draw vector fields and equipotential lines in two and three dimensions.
- Calculate the field of a wire and a solenoid with the Biot-Savart law.
- Measure how field strength changes with distance.

## Relevant theory

The electric field points from positive to negative charge and is perpendicular to equipotential lines, because $\mathbf{E} = -\nabla V$. The magnetic field of a current forms closed loops whose direction follows the right-hand rule. Both obey superposition.

## Mathematical derivations

**Long wire.** By symmetry, $B$ is constant on a circle of radius $r$ round the wire. Ampere's law then gives $B\cdot2\pi r = \mu_0I$, so $B = \mu_0I/2\pi r$.

**Solenoid axis.** A circular loop of radius $a$ produces $\mu_0Ia^2/2(a^2+s^2)^{3/2}$ on its axis at distance $s$. Adding $`n\,ds`$ loops along a coil of length $\ell$:

```math
B_z = \frac{\mu_0nI}{2}\left[\frac{z+\ell/2}{\sqrt{(z+\ell/2)^2+a^2}} - \frac{z-\ell/2}{\sqrt{(z-\ell/2)^2+a^2}}\right]
```

For a very long coil this tends to $\mu_0nI$ inside, and to half of that at each end.

**Dipole.** On the axis the two $1/r^2$ fields nearly cancel. Their difference falls as $1/r^3$.

## Governing equations

```math
\mathbf{E} = \frac{1}{4\pi\varepsilon_0}\sum_k q_k\frac{\mathbf{r}-\mathbf{r}_k}{|\mathbf{r}-\mathbf{r}_k|^3}, \qquad
V = \frac{1}{4\pi\varepsilon_0}\sum_k\frac{q_k}{|\mathbf{r}-\mathbf{r}_k|}, \qquad
d\mathbf{B} = \frac{\mu_0I}{4\pi}\frac{d\boldsymbol\ell\times\mathbf{r}}{r^3}
```

## Assumptions and parameter selection

- Charges are points in vacuum, and all fields are static.
- Wires are infinitely thin and carry steady current.
- Charges of 1 nC and spacings of a few centimetres give fields of a practical size.
- The solenoid has 100 turns, a length of 20 cm, a radius of 2 cm and a current of 2 A. Each turn is divided into 60 straight pieces.

## Methodology

1. Sum the contribution of every charge at each grid point.
2. Draw arrows of equal length to show direction, and equipotential lines to show strength.
3. Fit the slope of field against distance on logarithmic axes.
4. Cut each wire into short pieces and add their Biot-Savart contributions.
5. Integrate $\mathbf{E}$ over a sphere to check Gauss's law.

## Software requirements

MATLAB R2024b. No toolboxes are needed.

## Installation and execution

```matlab
% from the repository root
runAllProjects(7)
runAllTests(7)
```

## Simulation graphs

![Electric field maps](figures/01_electric_field_maps.png)
![Field against distance](figures/02_field_vs_distance.png)
![Three-dimensional dipole field](figures/03_dipole_3d.png)
![Magnetic field of a wire](figures/04_wire_magnetic_field.png)
![Solenoid](figures/05_solenoid.png)

## Numerical results

| Source | Falls as | Measured slope |
|---|---|---|
| Point charge | $1/r^2$ | −2.0000 |
| Dipole, far away | $1/r^3$ | −3.0000 |
| Long wire | $1/r$ | −1.0000 |

| Solenoid field | Biot-Savart | Finite-coil formula |
|---|---|---|
| Centre | 1.2334 mT | 1.2322 mT |
| End | 0.6258 mT | 0.6252 mT |
| Ideal long coil, $\mu_0nI$ | – | 1.2566 mT |

Full output: [`results/em_field_results.txt`](results/em_field_results.txt).

## Verification and validation

| Check | Expected | Actual |
|---|---|---|
| Flux with +1, −2, +3 nC inside a sphere | 225.882 V·m | 225.880 V·m |
| Flux with the charge outside | 0 | −3.0 × 10⁻⁵ V·m |
| 2 m wire, 10 A, 5 cm away | 39.950094 µT | 39.950094 µT |
| Solenoid: helix against formula | close | within 0.105 % |
| Automated tests | 10 pass | 10 pass |

The tests also confirm $\mathbf{E} = -\nabla V$ by numerical differentiation and Ampere's law round a square path. The small solenoid difference is expected, because the formula treats the winding as a smooth sheet of current.

## Limitations

- Vacuum only: no dielectrics, conductors or magnetic cores.
- The field at a charge or on a wire is undefined and is returned as `NaN`.
- Arrows show direction only, not strength.
- Time-varying fields are not included.

## What I learned

- Symmetry makes Gauss's and Ampere's laws powerful, and numerical integration covers the cases without it.
- A dipole's field weakens faster than a single charge's because its two charges nearly cancel.
- $\mu_0nI$ overestimates a real coil's field, by 2 % at the centre here and by half at its ends.

## Possible future improvements

- Add line charges, charged plates and rings.
- Draw continuous field lines.
- Add a Helmholtz coil pair.
