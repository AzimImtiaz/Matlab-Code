# Project 05: Signals and Systems – From Convolution to Sampling

**Course:** EEE 237 – Signals and Systems (Level-2)

## Project overview

This project follows one real problem through the whole course: a vibration sensor whose signal must be filtered, sampled and reconstructed. The filter is analysed by convolution, by the Laplace transform and by the Fourier transform. All three must give the same answer. The filter is then used to prevent aliasing, and the sampling rate is chosen by calculation.

It continues Level-1 Project 06, which covers Fourier series and the DFT.

## Engineering problem statement

A sensor signal lies between 0 and 100 Hz. A nearby machine adds a 430 Hz tone. The converter samples at 500 Hz. After sampling, the interference looks like a real 70 Hz vibration, and no later processing can remove it. The engineer must decide which filter and which sampling rate are enough.

## Objectives

- Test whether an unknown system is linear and time-invariant.
- Calculate a pulse response by convolution and by Laplace transform.
- Obtain the frequency response in three independent ways.
- Predict and demonstrate aliasing.
- Choose a sampling rate for a given alias level and measure reconstruction error.

## Relevant theory

**Linear time-invariant (LTI) system.** It obeys superposition, and a delayed input gives the same output, equally delayed. The impulse response $h(t)$ then describes it completely.

**Convolution.** Any input can be seen as a row of thin impulses. Adding their responses gives the output.

**Laplace transform.** Convolution in time becomes multiplication in $s$. The poles show stability and the shape of the response.

**Fourier transform.** For a stable system it is the Laplace transform on the imaginary axis. It gives the gain and phase for each frequency.

**Sampling.** Sampling at $f_s$ repeats the spectrum every $f_s$. Copies overlap if the signal contains anything above $f_s/2$, and this is aliasing.

## Mathematical derivations

**Filter.** The second-order Butterworth low-pass filter is

```math
H(s) = \frac{\omega_c^2}{s^2 + \sqrt{2}\,\omega_c s + \omega_c^2}, \qquad |H(j\omega)| = \frac{1}{\sqrt{1 + (\omega/\omega_c)^4}}
```

**Inverse transform.** With distinct poles $p_k$, partial fractions give

```math
x(t) = \sum_k \frac{N(p_k)}{D'(p_k)}\,e^{p_k t}
```

**Pulse response.** A pulse of length $T$ is a step minus a delayed step, so $X(s) = (1 - e^{-sT})/s$. The output is $y(t) = y_{step}(t) - y_{step}(t - T)$.

**Alias frequency.** A tone $f$ and a tone $f - kf_s$ have the same samples, because they differ by $k$ whole turns between samples. The one inside $0 \dots f_s/2$ is seen:

```math
f_a = \left|f - f_s\,\mathrm{round}(f/f_s)\right|
```

**Sampling rate.** The lowest frequency that folds into the wanted band $0 \dots f_b$ is $f_s - f_b$. Requiring $`|H(f_s - f_b)| \le r\,|H(f_b)|`$ gives

```math
f_s = f_b + f_c\left(\frac{1 + (f_b/f_c)^4}{r^2} - 1\right)^{1/4}
```

## Governing equations

```math
y(t) = \int_0^t x(\tau)h(t - \tau)\,d\tau, \qquad
x(t) = \sum_n x[n]\,\mathrm{sinc}(f_st - n)
```

## Assumptions and parameter selection

| Quantity | Value | Reason |
|---|---|---|
| Wanted band | 0 to 100 Hz, tones at 40 and 90 Hz | Typical machine vibration |
| Interference | 430 Hz, amplitude 0.6 | Folds to 70 Hz, inside the band |
| Filter corner | 150 Hz | Above the band, below the interference |
| Sampling rate under test | 500 Hz | Five times the band, which looks safe but is not |

- Samples have no quantisation error or timing jitter.
- Reconstruction uses 8 s of samples, because the ideal formula needs infinitely many.

## Methodology

1. `checkLTI` tests a system given only as a function.
2. `convolveSignals` implements the definition and the FFT method.
3. `inverseLaplace` finds poles and residues.
4. `frequencyResponse`, `fourierTransform` and `toneAmplitude` give the three frequency responses.
5. `aliasFrequency` and `requiredSamplingRate` do the sampling design.
6. `reconstruct` compares ideal interpolation with a zero-order hold.

### Design decisions

| Decision | Reason |
|---|---|
| One system throughout | Shows that the methods are different views of the same thing |
| Trapezoidal convolution | Error falls with the square of the step, at almost no extra cost |
| Zero padding before the FFT | Without it, the end of the output wraps round to the beginning |
| Own functions instead of toolbox commands | Every step can be explained; MATLAB's `conv` and `residue` are used only for checking |

## Software requirements

MATLAB R2024b, no toolboxes.

## Installation and execution

```matlab
% from the repository root
runAllProjects(5, 2)     % project 05 of Level-2
runAllTests(5, 2)
```

## Simulation graphs

![Time domain](figures/01_time_domain.png)
![Frequency domain](figures/02_frequency_domain.png)
![Aliasing](figures/03_aliasing.png)
![Reconstruction](figures/04_reconstruction.png)

## Numerical results

| Amplitude after sampling at 500 Hz | 40 Hz | 90 Hz | 70 Hz (alias) |
|---|---|---|---|
| Without filter | 1.000 | 0.500 | 0.600 |
| With filter | 0.997 | 0.470 | 0.072 |

The filter reduces the alias 8 times, but 0.072 is still 14 % of the 90 Hz tone. For aliases below 1 %, this filter needs **1669 Hz**, which is 8.3 times the Nyquist rate of the band.

| Sampling rate | Sinc error | Zero-order hold error |
|---|---|---|
| 170 Hz (below Nyquist) | 63 % | 97 % |
| 200 Hz | 0.14 % | 86 % |
| 500 Hz | 0.008 % | 38 % |
| 1000 Hz | 0.002 % | 19 % |

About three quarters of the hold error power is simply a delay of half a sample. For slow tones the error is a ramp from 0 to $T$, and its mean, $T/2$, holds 75 % of the power.

Full output: [`results/signals_results.txt`](results/signals_results.txt).

## Verification and validation

| Check | Result |
|---|---|
| Pulse response, convolution against Laplace | Differ by at most 9 × 10⁻⁶ |
| $H(j\omega)$ against the transform of $h(t)$ | Differ by at most 7 × 10⁻⁶ |
| Overshoot | 4.32 %, theory $e^{-\pi}$ = 4.32 % |
| Convolution against a closed form and MATLAB's `conv` | Equal; error falls 4 times when the step is halved |
| Residues against MATLAB's `residue` | Equal |
| Parseval's theorem | Time and frequency energy agree with $\omega_c/(2\sqrt2)$ |
| Zero-order hold loss at 90 Hz | Equals $\mathrm{sinc}(f/f_s)$ |
| Automated tests | 13 pass |

## Limitations

- `inverseLaplace` supports distinct poles only and reports an error for repeated ones.
- `checkLTI` can disprove a property but cannot prove it for every input.
- Quantisation noise is not included.

## What I learned

- "Sample at twice the highest frequency" is about everything in the signal, not only the part I want.
- A simple filter and a high sampling rate can replace a complicated filter. This is why oversampling is popular.
- My first time-invariance test called a mixer time-invariant, because the test delay was exactly one period of the mixer. Two unrelated delays fixed it.

## Interview questions

**Can aliasing be removed after sampling?** No. The samples of the interference and of a real 70 Hz signal are identical, so the information is lost.

**Why is the convolution flipped?** The output now depends on inputs of the past. An input $\tau$ seconds ago is weighted by $h(\tau)$, so one of the two signals runs backwards.

**Why use the FFT for convolution?** The direct method needs about $N^2/2$ multiplications and the FFT method about $N\log N$. For long signals the difference is very large.

**What is the difference between the Laplace and Fourier transforms here?** Laplace also describes transients and unstable systems. Fourier is the special case $s = j\omega$ and exists only if the imaginary axis is in the region of convergence.

## Possible future improvements

- Add higher filter orders and compare the required sampling rates.
- Add quantisation and calculate the signal-to-noise ratio.
- Support repeated poles.
