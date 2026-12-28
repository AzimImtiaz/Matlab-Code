# Project 06: Fourier Series and Signal Analysis Laboratory

**Courses:** EEE 111 – Electrical Circuits-I and PHY 121 (Level-1)

## Project overview

This project breaks periodic waveforms into harmonics and builds them up again. Coefficients are found by numerical integration and compared with hand-derived formulas. Reconstruction error, the Gibbs overshoot and frequency spectra are also studied.

## Engineering problem statement

Switching circuits and rectifiers produce waveforms that are not sinusoidal. To predict how such a signal affects a circuit or filter, an engineer needs its harmonic content and needs to know how many harmonics give an adequate approximation.

## Objectives

- Calculate Fourier coefficients directly from their integral definitions.
- Reconstruct signals with different numbers of harmonics.
- Measure the approximation error.
- Produce frequency spectra from both the series and sampled data.

## Relevant theory

A periodic signal can be written as a mean value plus sine and cosine waves at multiples of its fundamental frequency. Symmetry removes terms: odd signals have only sines, even signals have only cosines, and half-wave symmetric signals have only odd harmonics.

## Mathematical derivations

**Coefficients.** Sines and cosines of different harmonics average to zero over a period (orthogonality). Multiplying $f(t)$ by one harmonic and integrating therefore isolates its coefficient.

**Square wave.** The signal is odd, so $a_n = 0$ and

```math
b_n = \frac{2}{T}\left[\int_0^{T/2}A\sin n\omega_0t\,dt - \int_{T/2}^{T}A\sin n\omega_0t\,dt\right]
= \frac{2A}{n\pi}(1 - \cos n\pi) = \frac{4A}{n\pi}\ \text{for odd } n,\ 0\ \text{for even } n
```

**RMS error.** From Parseval's theorem, the power left out by stopping at harmonic $N$ is

```math
e_N^2 = \overline{f^2} - a_0^2 - \frac12\sum_{n=1}^{N}(a_n^2 + b_n^2)
```

## Governing equations

```math
f(t) = a_0 + \sum_{n=1}^{\infty}\left(a_n\cos n\omega_0t + b_n\sin n\omega_0t\right), \qquad \omega_0 = \frac{2\pi}{T}
```

```math
a_0 = \frac1T\int_0^T f\,dt, \quad a_n = \frac2T\int_0^T f\cos n\omega_0t\,dt, \quad b_n = \frac2T\int_0^T f\sin n\omega_0t\,dt
```

| Waveform (peak $A$) | Non-zero coefficients |
|---|---|
| Square | $b_n = 4A/n\pi$, odd $n$ |
| Sawtooth | $b_n = 2A(-1)^{n+1}/n\pi$ |
| Triangle | $a_n = 8A/n^2\pi^2$, odd $n$ |
| Half-wave rectified | $a_0 = A/\pi$, $b_1 = A/2$, $a_n = -2A/\pi(n^2-1)$, even $n$ |
| Full-wave rectified | $a_0 = 2A/\pi$, $a_n = -4A/\pi(n^2-1)$, even $n$ |

## Assumptions and parameter selection

- The period is 20 ms (50 Hz) and the amplitude is 1. For the rectified waves, $T$ is the supply period.
- Integration uses the midpoint rule with 20 000 strips. Its sample points never fall on the jumps of the square or sawtooth wave.
- The sampled signal covers exactly 10 periods, so its spectrum has no leakage.

## Methodology

1. Generate each waveform from its definition.
2. Integrate to find the coefficients and compare them with the formulas.
3. Rebuild the signal with 1, 5 and 25 harmonics.
4. Calculate RMS error from Parseval's theorem.
5. Measure the peak near a jump and compare it with the Gibbs limit.
6. Compute a sampled signal's spectrum from the DFT definition.

## Software requirements

MATLAB R2024b. No toolboxes are needed.

## Installation and execution

```matlab
% from the repository root
runAllProjects(6)
runAllTests(6)
```

## Simulation graphs

![Time and frequency domains](figures/01_time_and_frequency.png)
![Reconstruction](figures/02_reconstruction.png)
![Error and Gibbs overshoot](figures/03_error_and_gibbs.png)
![Harmonic spectra](figures/04_harmonic_spectra.png)

In the reconstruction figure, grey is the original wave and blue is the partial sum.

## Numerical results

RMS error after $N$ harmonics:

| Waveform | $N$ = 1 | $N$ = 5 | $N$ = 25 | $N$ = 101 |
|---|---|---|---|---|
| Square | 0.4352 | 0.2587 | 0.1248 | 0.0630 |
| Sawtooth | 0.3615 | 0.1917 | 0.0891 | 0.0447 |
| Triangle | 0.0694 | 0.0155 | 0.0018 | 0.0002 |
| Half-wave rectified | 0.1539 | 0.0162 | 0.0015 | 0.0002 |
| Full-wave rectified | 0.3078 | 0.0324 | 0.0029 | 0.0004 |

Waves with jumps have coefficients that fall as $1/n$. Continuous waves fall as $1/n^2$, so they need far fewer harmonics.

Full output: [`results/fourier_results.txt`](results/fourier_results.txt).

## Verification and validation

| Check | Expected | Actual |
|---|---|---|
| Integrated against derived coefficients | equal | largest error 2.6 × 10⁻⁷ |
| DFT amplitudes | 3, 1.5, 0.5 | 3.000000, 1.500000, 0.500000 |
| Gibbs overshoot, $N$ = 199 | 8.949 % of the jump | 8.949 % |
| Automated tests | 9 pass | 9 pass |

The tests also compare the DFT with MATLAB's `fft` and the Parseval error with a direct calculation.

## Limitations

- Periodic signals only; the Fourier transform is not covered.
- The direct DFT needs $N^2$ operations, so it suits short records.
- A record that does not hold whole periods would show spectral leakage.

## What I learned

- Smoother signals need fewer harmonics.
- Adding harmonics makes the overshoot at a jump narrower but not smaller.
- RMS error can fall towards zero while the peak error near a jump does not.

## Possible future improvements

- Show spectral leakage and window functions.
- Pass harmonics through the RLC filter of Project 03.
- Calculate total harmonic distortion.
