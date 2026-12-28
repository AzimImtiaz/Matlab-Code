# Project 04: Numerical Methods Engineering Toolbox

**Course:** EEE 123 – Computing Method and Techniques (Level-1)

## Project overview

This is a set of hand-written numerical methods applied to small electrical problems. It covers root finding, linear systems, integration, curve fitting and interpolation. MATLAB's own solvers appear only as references for measuring error.

## Engineering problem statement

Many circuit equations have no closed-form solution. A diode in series with a resistor is a simple example. Engineers need numerical methods, and need to know how fast and how accurate each one is.

## Objectives

- Implement each algorithm from its definition.
- Record every iteration in a table.
- Measure absolute error, relative error and order of convergence.
- Compare methods that solve the same problem.

## Relevant theory

| Task | Methods | Convergence |
|---|---|---|
| Roots | Bisection | Bracket halves each step |
| | False position | Linear, slow for strongly curved functions |
| | Newton-Raphson | Quadratic near a simple root |
| Linear systems | Gaussian elimination, LU | Direct, finite number of steps |
| | Gauss-Seidel | Iterative, guaranteed for strictly diagonally dominant matrices |
| Integration | Trapezoidal | Error ∝ $h^2$ |
| | Simpson's 1/3 | Error ∝ $h^4$ |

## Mathematical derivations

**Newton-Raphson.** Keep the first two terms of the Taylor series and set the result to zero:

```math
0 \approx f(x_k) + f'(x_k)(x_{k+1} - x_k) \;\Rightarrow\; x_{k+1} = x_k - \frac{f(x_k)}{f'(x_k)}
```

**False position.** The chord through $(a, f_a)$ and $(b, f_b)$ crosses zero at $x = (a f_b - b f_a)/(f_b - f_a)$.

**LU decomposition.** Elimination multipliers are stored in $L$ and the reduced matrix in $U$, giving $PA = LU$. Solving $Ly = Pb$ and then $Ux = y$ allows many right-hand sides to share one factorisation.

**Simpson's rule.** A parabola through three equally spaced points has area $\frac{h}{3}(f_0 + 4f_1 + f_2)$. Adding the strip pairs gives the composite rule.

**Least-squares line.** Setting the derivatives of $\sum(y_i - mx_i - c)^2$ to zero gives $m = S_{xy}/S_{xx}$ and $c = \bar y - m\bar x$.

## Governing equations

Diode operating point, from KCL:

```math
f(v) = \frac{V_s - v}{R} - I_s\left(e^{v/V_T} - 1\right) = 0
```

Gauss-Seidel update, using new values as soon as they are known:

```math
x_i^{new} = \frac{1}{a_{ii}}\left(b_i - \sum_{j<i}a_{ij}x_j^{new} - \sum_{j>i}a_{ij}x_j^{old}\right)
```

Energy lost in the resistor of a charging RC circuit, used as the test integral:

```math
W = \int_0^T \frac{V^2}{R}e^{-2t/RC}\,dt = \frac{CV^2}{2}\left(1 - e^{-2T/RC}\right)
```

## Assumptions and parameter selection

- Diode: 5 V supply, 1 kΩ, $I_s$ = 1 pA, $V_T$ = 25.85 mV, ideality factor 1.
- The bracket [0.5, 0.65] V contains a sign change.
- The $3\times3$ conductance matrix is strictly diagonally dominant, so Gauss-Seidel must converge.
- The six V-I readings used for the line fit are illustrative values, not measurements.

## Methodology

1. Solve the diode equation with three methods and the same tolerance.
2. Solve one nodal system with three methods and check KCL.
3. Integrate with 4 to 256 intervals and measure the slope of the error.
4. Fit a line to scattered readings, and interpolate points on a smooth curve.

## Software requirements

MATLAB R2024b. No toolboxes are needed.

## Installation and execution

```matlab
% from the repository root
runAllProjects(4)
runAllTests(4)
```

## Simulation graphs

![Convergence of iterative methods](figures/01_convergence.png)
![Integration error](figures/02_integration_error.png)
![Fit and interpolation](figures/03_fit_and_interpolation.png)

## Numerical results

**Diode voltage** (reference 0.574147339190 V, current 4.4259 mA):

| Method | Iterations | Absolute error | Relative error |
|---|---|---|---|
| Bisection | 38 | 1.5 × 10⁻¹³ V | 2.6 × 10⁻¹³ |
| False position | 134 | 4.5 × 10⁻¹² V | 7.8 × 10⁻¹² |
| Newton-Raphson | 8 | 1.1 × 10⁻¹⁶ V | 1.9 × 10⁻¹⁶ |

False position is slower than bisection here. The exponential is so curved that one end of the bracket never moves.

**Integration** (relative error):

| Intervals | Trapezoidal | Simpson |
|---|---|---|
| 16 | 1.2 × 10⁻² | 1.1 × 10⁻⁴ |
| 256 | 4.6 × 10⁻⁵ | 1.7 × 10⁻⁹ |

Iteration tables and all other values are in [`results/numerical_methods_results.txt`](results/numerical_methods_results.txt).

## Verification and validation

| Check | Expected | Actual |
|---|---|---|
| Trapezoidal order | 2 | 2.000 |
| Simpson order | 4 | 4.000 |
| KCL residual after elimination | 0 A | 2.2 × 10⁻¹⁶ A |
| Gauss-Seidel against direct solution | equal | within 4.0 × 10⁻¹¹ V, 34 iterations |
| Automated tests | 14 pass | 14 pass |

The tests include a zero pivot that needs a row swap, a system that fails without pivoting, a one-equation system, singular matrices and functions with no root.

## Limitations

- Bracketing methods need a sign change, so they miss roots where the curve only touches zero.
- Newton-Raphson needs the derivative and a reasonable starting point.
- The loops are written for clarity, so they are slower than MATLAB's built-in solvers on large systems.

## What I learned

- A more sophisticated method is not always faster; the shape of the function matters.
- Partial pivoting is needed for accuracy, not only to avoid dividing by zero.
- Plotting error on logarithmic axes shows the order of a method directly.

## Possible future improvements

- Add the secant method and Romberg integration.
- Improve false position with the Illinois modification.
- Add an error estimate that chooses the step size automatically.
