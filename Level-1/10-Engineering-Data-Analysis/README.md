# Project 10: Engineering Data Analysis and Curve Fitting

**Courses:** EEE 123 – Computing Method and Techniques and MATH-121 (Level-1)

## Project overview

This project fits models to noisy data and interpolates between exact points. It implements linear and polynomial least squares, Lagrange and Newton interpolation, and error analysis. It also shows two common failures: overfitting and extrapolation.

> **The data are synthetic.** They come from a known law plus random noise with a fixed seed. No laboratory measurements are used. Knowing the true law makes it possible to judge each fit against the right answer.

## Engineering problem statement

Measurements always contain noise. An engineer must extract a reliable relationship from them, state how good it is, and avoid a model that follows the noise.

## Objectives

- Derive and solve the least-squares normal equations.
- Recover known parameters from noisy data.
- Choose a polynomial degree using held-out data.
- Compare two interpolation methods and show where they fail.

## Relevant theory

**Regression** finds the curve with the smallest total squared error and does not pass through every point. **Interpolation** passes through every point exactly, so it suits accurate data and is unsuitable for noisy data.

## Mathematical derivations

**Normal equations.** For a model $\mathbf{y} \approx \mathbf{X}\mathbf{c}$ whose columns are powers of $x$, set the gradient of the squared error to zero:

```math
\frac{\partial}{\partial\mathbf{c}}\|\mathbf{y} - \mathbf{X}\mathbf{c}\|^2 = -2\mathbf{X}^T(\mathbf{y} - \mathbf{X}\mathbf{c}) = 0
\;\Rightarrow\; \mathbf{X}^T\mathbf{X}\,\mathbf{c} = \mathbf{X}^T\mathbf{y}
```

**Scaling.** Powers of a temperature such as 300 differ by orders of magnitude, which makes $\mathbf{X}^T\mathbf{X}$ sensitive to round-off. Using $z = (x - \bar x)/s$ keeps every value between about −1 and 1.

**Newton's form.** Divided differences are built from a table:

```math
f[x_i, \dots, x_{i+k}] = \frac{f[x_{i+1}, \dots, x_{i+k}] - f[x_i, \dots, x_{i+k-1}]}{x_{i+k} - x_i}
```

## Governing equations

```math
RMSE = \sqrt{\frac1n\sum(y_i - \hat y_i)^2}, \qquad R^2 = 1 - \frac{\sum(y_i - \hat y_i)^2}{\sum(y_i - \bar y)^2}
```

```math
p(x) = \sum_k y_k\prod_{j\ne k}\frac{x - x_j}{x_k - x_j}\ \text{(Lagrange)}, \qquad
p(x) = c_1 + c_2(x-x_1) + c_3(x-x_1)(x-x_2) + \dots\ \text{(Newton)}
```

## Assumptions and parameter selection

| Dataset | True law | Noise (RMS) |
|---|---|---|
| Resistor, 20 points | $I = V/100$ | 0.8 mA |
| Wire, 31 points | $R = 10(1 + 4\times10^{-3}T + 6\times10^{-6}T^2)$ Ω | 0.05 Ω |

The noise is random, independent and normally distributed, and the $x$ values are exact. The wire coefficients are illustrative.

## Methodology

1. Generate the data with a fixed random seed and save them as CSV files.
2. Fit a line to the resistor data and check the residuals for a pattern.
3. Fit degrees 1 to 8 to two thirds of the wire data and test them on the rest.
4. Interpolate an RC charging curve with both methods.
5. Demonstrate extrapolation error and Runge's example.

`gaussElimination` and `lagrangeInterpolation` are reused from [Project 04](../04-Numerical-Methods-Toolbox).

## Software requirements

MATLAB R2024b. No toolboxes are needed.

## Installation and execution

```matlab
% from the repository root
runAllProjects(10)
runAllTests(10)
```

Keep the `04-Numerical-Methods-Toolbox` folder, which this project uses.

## Simulation graphs

![Linear regression](figures/01_linear_regression.png)
![Polynomial regression](figures/02_polynomial_regression.png)
![Interpolation](figures/03_interpolation.png)

## Numerical results

**Resistor:** estimated 100.182 Ω against a true 100 Ω (0.18 % error), RMSE 0.707 mA, $R^2$ = 0.999397.

**Wire:**

| Degree | Training RMSE | Held-out RMSE | RMSE to true law |
|---|---|---|---|
| 1 | 0.4393 Ω | 0.4220 Ω | 0.4295 Ω |
| **2** | 0.0465 Ω | **0.0534 Ω** | **0.0067 Ω** |
| 4 | 0.0429 Ω | 0.0562 Ω | 0.0182 Ω |
| 8 | 0.0378 Ω | 0.0684 Ω | 0.0275 Ω |

Training error keeps falling as the degree rises, but held-out error is lowest at degree 2, the degree of the true law. Higher degrees fit noise. The straight line has $R^2$ = 0.993 and is still a poor model, as its curved residuals show.

**Interpolation:** five points give a maximum error of 2.1 mV inside the data. Extrapolated to $t$ = 8 s, the polynomial gives 2.73 V instead of 4.91 V.

Full output: [`results/data_analysis_results.txt`](results/data_analysis_results.txt).

## Verification and validation

| Check | Expected | Actual |
|---|---|---|
| RMSE of the quadratic fit | close to the 0.05 Ω noise | 0.0475 Ω |
| Lagrange against Newton | equal | differ by 1.8 × 10⁻¹⁵ |
| Condition number after scaling | much smaller | 1.4 × 10¹⁰ reduced to 13 |
| Automated tests | 9 pass | 9 pass |

The tests also compare fits with MATLAB's `polyfit`, confirm that residuals are orthogonal to the model, and check that the slope is unbiased over 200 random datasets.

## Limitations

- Synthetic data only.
- All points have equal weight, and outliers are not handled.
- High-degree polynomials remain unsuitable for normal equations even after scaling.

## What I learned

- A high $R^2$ does not prove that a model is right; residuals must be checked.
- Held-out data reveal overfitting that training error hides.
- Adding equally spaced points can make polynomial interpolation worse.

## Possible future improvements

- Replace the synthetic data with laboratory measurements.
- Add weighted least squares and confidence intervals.
- Add cubic spline interpolation.
