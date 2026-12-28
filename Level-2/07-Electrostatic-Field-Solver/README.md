# Project 07: Electrostatic Field Solver

**Course:** EEE 241 – Electromagnetic Fields and Waves (Level-2)

## Project overview

This project solves Laplace's and Poisson's equations in two dimensions on a grid. It handles electrodes, dielectrics and space charge, and calculates potential, field, capacitance and stored energy. It is applied to a grounded trough, a coaxial cable, a plate capacitor with fringing field, and a gap with space charge.

It continues Level-1 Project 07, which adds the fields of known point charges. Here the charges are unknown and only the electrode voltages are given.

## Engineering problem statement

Textbook formulas exist only for simple shapes. Real insulation has edges, layers and corners, and it fails where the field is highest. An engineer needs a numerical solver, and must know how far to trust it.

## Objectives

- Derive the discrete equations from Gauss's law, including different dielectrics.
- Show that the error falls with the square of the grid step.
- Compare direct and iterative solution.
- Calculate capacitance in two ways and compare with theory.
- Measure how wrong $C = \varepsilon w/d$ is for real plates.

## Relevant theory

**Poisson's equation.** Gauss's law $\nabla\cdot\mathbf{D} = \rho$ with $\mathbf{E} = -\nabla V$ gives $\nabla\cdot(\varepsilon\nabla V) = -\rho$. Without charge it becomes Laplace's equation.

**Meaning of Laplace's equation.** The potential at a point is the mean of the potential around it. It therefore has no maximum inside a charge-free region. The highest potential and the strongest field are at the boundary.

**Uniqueness.** If the potential satisfies the equation and all boundary conditions, it is the only solution. This is why any method that satisfies both gives the right answer.

**Dielectric boundary.** The normal part of $\mathbf{D}$ is continuous, so the field is weaker in the material with higher permittivity.

## Mathematical derivations

**Discrete Gauss's law.** Take a box of side $h$ around a node. The flux per metre to the right-hand neighbour is

```math
\psi = \varepsilon_{link}\,\frac{V_1 - V_2}{h}\,h = \varepsilon_{link}(V_1 - V_2)
```

where $\varepsilon_{link}$ is the mean of the two cells beside the link. Adding four sides:

```math
\sum_{k=1}^{4}\varepsilon_k(V_0 - V_k) = \rho h^2
```

With one material and no charge, $V_0$ is simply the mean of its four neighbours. At an edge without electrode, the missing link carries no flux, which is an insulating boundary or a line of symmetry.

**Trough.** Separation of variables with a lid at $V_0$ gives

```math
V(x,y) = \sum_{n\ odd}\frac{4V_0}{n\pi}\,\frac{\sinh(n\pi y/a)}{\sinh(n\pi b/a)}\sin\frac{n\pi x}{a}
```

**Coaxial cable.** The field and the capacitance per metre are

```math
E(r) = \frac{V}{r\ln(b/a)}, \qquad C = \frac{2\pi\varepsilon}{\ln(b/a)}
```

The strongest field, $V/(a\ln(b/a))$, is lowest when $\ln(b/a) = 1$, so $a = b/e$.

**Energy and charge.** With the system matrix $A$, the stored energy is $W = \tfrac12V^TAV$ and the electrode charge is the sum of $AV$ over its nodes. Then $C = Q/V = 2W/V^2$.

**Successive over-relaxation.** Each update moves $\omega$ times the Gauss-Seidel step. For a square of $N$ steps the best factor is $\omega = 2/(1 + \sin(\pi/N))$.

## Governing equations

```math
\nabla\cdot(\varepsilon\nabla V) = -\rho, \qquad \mathbf{E} = -\nabla V, \qquad W = \tfrac12\int\varepsilon E^2\,dA
```

## Assumptions and parameter selection

| Problem | Data |
|---|---|
| Trough | 1 m square, lid 100 V, other sides grounded |
| Coaxial cable | $a$ = 1 mm, $b$ = 4 mm, polyethylene ($\varepsilon_r$ = 2.3), 1 kV |
| Plate capacitor | 10 mm wide, gap 1 to 16 mm, air |
| Space charge | Plates 10 mm apart, 100 V, uniform charge |

- Fields do not change along the third direction, so all results are per metre.
- Dielectrics are linear, and charge is given, not calculated.
- The plate capacitor is inside a grounded box 40 mm away.

## Methodology

1. `makeGrid` defines geometry, permittivity and charge.
2. `assembleSystem` builds the sparse matrix from the box equation.
3. `solvePotential` solves it and returns field, charge and energy.
4. `relaxPotential` solves the same problem by over-relaxation.
5. `troughSeries`, `coaxialGrid` and `plateCapacitorGrid` define the test problems.
6. `stripCapacitance` calculates the plate capacitor again by the method of moments.

### Design decisions

| Decision | Reason |
|---|---|
| Boxes instead of replacing derivatives by differences | Charge is conserved exactly, even at dielectric boundaries |
| Permittivity stored per cell | A material boundary then lies on grid lines, not through nodes |
| Sparse direct solver as standard | Exact for the grid and fast up to several hundred thousand nodes |
| Method of moments as a check | It divides only the plates and needs no outer box, so its errors are of a different kind |

## Software requirements

MATLAB R2024b, no toolboxes.

## Installation and execution

```matlab
% from the repository root
runAllProjects(7, 2)     % project 07 of Level-2
runAllTests(7, 2)
```

## Simulation graphs

![Trough](figures/01_trough.png)
![Coaxial cable](figures/02_coaxial_cable.png)
![Plate capacitor](figures/03_plate_capacitor.png)
![Space charge](figures/04_space_charge.png)

## Numerical results

**Grid convergence.** The error at one point of the trough falls from 86 mV on an 8 × 8 grid to 0.09 mV on a 256 × 256 grid. Halving the step divides it by 4.00.

**Relaxation.** On a 64 × 64 grid, Gauss-Seidel needs 4768 sweeps and SOR with the best factor needs 190.

**Coaxial cable.** The capacitance is 91.9 pF/m and the theory gives 92.3 pF/m. The strongest field is 721 kV/m. The best inner radius is 1.47 mm, which reduces it to 680 kV/m.

**Plate capacitor**

| Width / gap | Grid solver | Method of moments | $\varepsilon_0w/d$ | Real value above ideal |
|---|---|---|---|---|
| 10 | 104.4 pF/m | 103.4 pF/m | 88.5 pF/m | 17 % |
| 5 | 58.4 pF/m | 57.5 pF/m | 44.3 pF/m | 30 % |
| 2.5 | 34.4 pF/m | 33.8 pF/m | 22.1 pF/m | 53 % |
| 0.625 | 15.2 pF/m | 14.6 pF/m | 5.5 pF/m | 165 % |

**Space charge.** With 70.8 µC/m³, the highest potential is 156 V, above both electrodes. Laplace's equation could never give this.

Full output: [`results/field_solver_results.txt`](results/field_solver_results.txt).

## Verification and validation

| Check | Result |
|---|---|
| Trough against the series solution | Error proportional to $h^2$ |
| Centre of the trough | Exactly 25 V, as symmetry requires |
| Poisson problem with a known solution | Within 0.3 mV of 1 V |
| Two dielectric layers | Equal to capacitors in series, 10 digits |
| Capacitance from charge and from energy | Equal to 10 digits |
| Total charge of all electrodes | Zero |
| Coaxial cable | Within 0.5 % |
| Plate capacitor against the method of moments | Within 1 % to 4 % |
| Method of moments against wide-plate and thin-wire formulas | Within 0.1 % |
| Automated tests | 10 pass |

The grid value is always slightly high. The grounded box adds some capacitance, and near a plate edge the field changes faster than the grid can follow.

## Limitations

- Square grid only. Round conductors become staircases, which causes most of the cable's 0.4 % error.
- At a sharp edge the true field is infinite, so the calculated peak field depends on the grid and must not be used for breakdown.
- Two dimensions only.

## What I learned

- Conservation is the best debugging tool: total charge must be zero whatever the shape.
- The usual capacitor formula is wrong by 17 % even for plates ten times wider than the gap.
- Two methods with different kinds of error are more convincing than one method on a finer grid.

## Interview questions

**Why does the maximum field matter more than the average?** Insulation fails locally. In this cable, the field at the inner conductor is four times the field at the shield.

**How do you know that your grid is fine enough?** I halve the step and check that the change falls as $h^2$. If it does, the remaining error is about one third of the last change.

**Why does SOR help so much?** Gauss-Seidel removes short-wave errors quickly but long-wave errors slowly. Over-relaxation speeds up the slow ones: sweeps grow with $N$ instead of $N^2$.

**What is the potential in the middle of a square box with one side at 100 V?** 25 V. Adding the four problems with one live side each gives a box fully at 100 V, and all four contribute equally.

## Possible future improvements

- Use triangles (finite elements) for round shapes.
- Refine the grid automatically where the field is high.
- Extend to magnetic fields.
