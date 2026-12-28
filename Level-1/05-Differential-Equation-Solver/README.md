# Project 05: Differential Equation Solver

**Course:** MATH-123 (Level-1)

## Project overview

This project implements the Euler, modified Euler and fourth-order Runge-Kutta methods. It applies them to first-order, second-order and coupled equations with known exact solutions, then measures accuracy and stability.

## Engineering problem statement

Circuits, motors and thermal systems are described by differential equations, and many have no simple solution. A numerical solver is only useful if its user can choose a step size that is both accurate and stable.

## Objectives

- Write three solvers that accept single equations and systems.
- Compare every solution with its exact answer.
- Measure the order of accuracy.
- Explain and demonstrate instability.

## Relevant theory

All three methods step forward using the slope $f(t, y)$. They differ in how many slopes they combine.

| Method | Slopes per step | Error at a fixed time |
|---|---|---|
| Euler | 1 | ∝ $h$ |
| Modified Euler (Heun) | 2 | ∝ $h^2$ |
| RK4 | 4 | ∝ $h^4$ |

## Mathematical derivations

**Euler.** Cutting the Taylor series $y(t+h) = y + hy' + \frac{h^2}{2}y'' + \dots$ after the second term gives $y_{n+1} = y_n + hf(t_n, y_n)$. Each step loses a term in $h^2$. Reaching a fixed time takes $1/h$ as many steps, so the total error is proportional to $h$.

**Second-order equations.** With $x_1 = y$ and $x_2 = y'$, the equation $y'' + 2y' + 5y = 10$ becomes

```math
x_1' = x_2, \qquad x_2' = 10 - 2x_2 - 5x_1
```

**Stability.** Applying a method to $y' = \lambda y$ gives $`y_{n+1} = g(\lambda h)\,y_n`$, where

```math
g_{Euler} = 1 + z, \quad g_{Heun} = 1 + z + \frac{z^2}{2}, \quad
g_{RK4} = 1 + z + \frac{z^2}{2} + \frac{z^3}{6} + \frac{z^4}{24}, \quad z = \lambda h
```

The numerical solution decays only if $|g| < 1$. For real negative $\lambda$, that means $|\lambda|h < 2$ for the two Euler methods and $|\lambda|h < 2.785$ for RK4.

## Governing equations

| Problem | Equation | Exact solution |
|---|---|---|
| First order | $y' + 2y = \sin t$, $y(0)=1$ | $\frac{2\sin t - \cos t}{5} + \frac65e^{-2t}$ |
| Second order | $y'' + 2y' + 5y = 10$, from rest | $2 - 2e^{-t}(\cos2t + \frac12\sin2t)$ |
| System | $x_1' = -2x_1 + x_2$, $x_2' = x_1 - 2x_2$ | $e^{-t} \pm e^{-3t}$ for $x(0) = (2, 0)$ |
| Stability test | $y' = -10y$, $y(0)=1$ | $e^{-10t}$ |

## Assumptions and parameter selection

- The step is constant and must divide the interval exactly; otherwise `timeGrid` reports an error.
- Large steps (0.4 and 0.2) are used in the plots so that the errors are visible.
- $\lambda = -10$ puts the Euler stability limit at a convenient $h = 0.2$.

## Methodology

1. Solve each problem and compare it with the exact solution at every step.
2. Halve the step five times and calculate the observed order.
3. Solve the stability problem on both sides of each limit.
4. Plot the boundary $|g(z)| = 1$ in the complex plane.

## Software requirements

MATLAB R2024b. No toolboxes are needed.

## Installation and execution

```matlab
% from the repository root
runAllProjects(5)
runAllTests(5)
```

## Simulation graphs

![First-order equation](figures/01_first_order.png)
![Second-order equation](figures/02_second_order.png)
![Coupled system](figures/03_coupled_system.png)
![Order of accuracy](figures/04_order_of_accuracy.png)
![Stability](figures/05_stability.png)

## Numerical results

Maximum error for the first-order problem:

| $h$ | Euler | Modified Euler | RK4 |
|---|---|---|---|
| 0.4 | 3.1 × 10⁻¹ | 8.7 × 10⁻² | 3.0 × 10⁻³ |
| 0.1 | 5.0 × 10⁻² | 3.5 × 10⁻³ | 7.0 × 10⁻⁶ |
| 0.0125 | 5.7 × 10⁻³ | 4.7 × 10⁻⁵ | 1.5 × 10⁻⁹ |

Computed value of $y' = -10y$ at $t = 3$ (exact 9.4 × 10⁻¹⁴):

| $h$ | Euler | Modified Euler | RK4 |
|---|---|---|---|
| 0.15 | 9.5 × 10⁻⁷ | 8.3 × 10⁻⁵ | 5.5 × 10⁻¹² |
| 0.25 | **130** | **339** | 5.5 × 10⁻³ |
| 0.30 | **1024** | **9537** | **24** |

Bold values are unstable: the true solution decays but the numerical one grows.

Full output: [`results/ode_solver_results.txt`](results/ode_solver_results.txt).

## Verification and validation

| Check | Expected | Actual |
|---|---|---|
| Observed order | 1, 2, 4 | 1.016, 2.028, 4.031 |
| Coupled system, RK4, $h$ = 0.1 | small | maximum error 3.2 × 10⁻⁵ |
| RK4 stability limit for $\lambda = -10$ | 0.2785 | stable at 0.27, unstable at 0.29 |
| Automated tests | 8 pass | 8 pass |

One test compares a single step of each method with values worked out by hand: 2, 2.5 and 65/24 for $y' = y$ with $h = 1$.

## Limitations

- The step size is fixed and there is no automatic error control.
- All three methods are explicit, so stiff equations need very small steps.
- Initial-value problems only.

## What I learned

- Accuracy and stability are separate: a stable step can still be inaccurate.
- Modified Euler is more accurate than Euler, but on the negative real axis it has the same stability limit.
- Any higher-order equation can be solved by a first-order solver once it is rewritten as a system.

## Possible future improvements

- Add adaptive step-size control.
- Add the implicit backward Euler method for stiff problems.
- Reuse these solvers on the circuits of Project 02.
