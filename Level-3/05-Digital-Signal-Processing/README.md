# Project 05: Digital Signal Processing

**Course:** EEE 365 – Digital Signal Processing (Level-3 Term-II)

## Project overview

This project implements the main tools of digital signal processing from their definitions: quantisation, reconstruction, convolution, the DFT, two fast Fourier transforms, windows, FIR filters and IIR filters. Every algorithm is written by hand. MATLAB's own functions are used only to check the results.

The practical part designs three filters for one specification and compares order, delay and computing cost. It continues Level-2 Project 05, which covers continuous systems and the first look at sampling.

## Engineering problem statement

A sampled signal must be separated from interference close to its band: pass 0–1000 Hz, stop above 1400 Hz, at 8 kHz sampling rate. Which filter needs the fewest operations, what does it do to the waveform, and will it still work when its coefficients are rounded to 16 bits?

## Learning objectives

- Predict quantisation noise, aliasing and reconstruction error.
- Explain the difference between linear and circular convolution.
- Derive the radix-2 and radix-4 FFT and count their operations.
- Choose a window for a given measurement.
- Design FIR and IIR filters and judge magnitude, phase and word-length effects.

## Engineering theory

**Sampling.** Samples at the rate $`f_s`$ cannot distinguish frequencies that differ by a multiple of $`f_s`$. A signal limited to $`f_{max} < f_s/2`$ can be recovered exactly with an infinite sum of sinc functions.

**LTI systems.** A difference equation describes a digital filter. Its impulse response defines the output through convolution. The filter is stable if all poles lie inside the unit circle.

**DFT and FFT.** The DFT compares a block of $`N`$ samples with $`N`$ complex oscillations. It treats the block as one period, so multiplication of two DFTs gives *circular* convolution. The FFT gives the same result with far fewer operations.

**Windows.** A tone that does not fit the block spreads over all bins (leakage). A window reduces the jump at the block ends. The price is a wider main lobe.

**FIR and IIR.** An FIR filter has only zeros, is always stable and can have exactly linear phase. An IIR filter also has poles. It reaches the same selectivity with a much lower order but distorts the phase.

## Mathematical derivations

**Quantisation noise.** An error that is uniform within one step $`q`$ has the power $`q^2/12`$. A full-scale sine with $`2^N`$ levels has the power $`(2^{N-1}q)^2/2`$, so

```math
SQNR = 10\log_{10}\left(\tfrac32\,2^{2N}\right) = 6.02N + 1.76\ \text{dB}
```

**Radix-2 FFT.** Splitting the sum into even and odd samples gives two DFTs of half length:

```math
X[k] = E[k] + W_N^k O[k], \qquad X[k+N/2] = E[k] - W_N^k O[k], \qquad W_N = e^{-j2\pi/N}
```

After $`\log_2N`$ stages only DFTs of length 1 remain. Without the trivial factors $`W^0=1`$ the number of complex multiplications is $`\frac N2\log_2N-(N-1)`$.

**Radix-4 FFT.** Splitting into four parts needs three factors per butterfly. The remaining factors $`\pm1, \pm j`$ only swap or negate parts, so the count falls to $`\frac{3N}{8}\log_2N-(N-1)`$.

**Window method.** The ideal low-pass has the impulse response

```math
h_d[n] = \frac{\sin(\omega_c n)}{\pi n}
```

It is cut to $`M+1`$ points with a window. The frequency response is then smoothed by the spectrum of the window.

**Bilinear transform.** Replacing $`s = 2f_s\frac{z-1}{z+1}`$ maps the left half-plane into the unit circle. On the frequency axis,

```math
\Omega = 2f_s\tan(\omega/2)
```

The whole analogue axis is squeezed into $`0\ldots\pi`$. *Prewarping* calculates the analogue cutoff from this formula, so that the digital cutoff is exact.

## Governing equations

```math
y[n] = \sum_k b_k x[n-k] - \sum_{k\ge1} a_k y[n-k], \qquad X[k] = \sum_{n=0}^{N-1}x[n]e^{-j2\pi kn/N}
```

```math
|H_{B}|^2 = \frac{1}{1+\Omega^{2n}}, \qquad |H_{C}|^2 = \frac{1}{1+\varepsilon^2T_n^2(\Omega)}, \qquad \tau_g = -\frac{d\varphi}{d\omega}
```

## Variables and SI units

| Symbol | Meaning | Unit |
|---|---|---|
| $`f_s`$ | Sampling rate | Hz |
| $`N`$ | Block length, or word length in section 1 | samples, bits |
| $`q`$ | Quantisation step | same as signal |
| $`\omega`$ | Digital angular frequency | rad per sample |
| $`\Omega`$ | Analogue angular frequency | rad/s |
| $`\varepsilon`$, $`T_n`$ | Ripple factor, Chebyshev polynomial | 1 |
| $`\tau_g`$ | Group delay | samples |

## Assumptions and parameter selection

- All signals are synthetic, so that the exact answer is known.
- Specification: 0.1 dB pass-band ripple up to 1000 Hz, 60 dB attenuation from 1400 Hz, $`f_s`$ = 8 kHz.
- Multiplications per sample count the symmetric FIR structure and second-order sections. Zeros at $`z=-1`$ need no multiplication.
- Quantisation in section 9 affects only the coefficients, not the arithmetic.

## System architecture

```mermaid
flowchart LR
  X["signal"] --> Q["quantise<br/>reconstruct"]
  X --> T["dftDirect<br/>fftRadix2, fftRadix4"]
  W["windowFunction"] --> T
  W --> F["firWindow, kaiserDesign"]
  P["analogPrototype"] --> B["designIir<br/>prewarp, transform, bilinear"]
  F --> R["filterResponse<br/>magnitude, phase, delay"]
  B --> R
  B --> S["sosFilter"]
  T --> O["overlapAdd"]
```

## Implementation methodology

1. Both FFTs reorder the input by digit reversal and then work in stages without recursion. They count their operations.
2. `windowFunction` includes the Kaiser window with its Bessel series.
3. `designIir` transforms poles and zeros, not polynomials: prototype, frequency transformation, bilinear transform.
4. The poles are paired with the nearest zeros into second-order sections.
5. `overlapAdd` filters long signals block by block with the radix-2 FFT.

| Design decision | Reason |
|---|---|
| Poles and zeros instead of polynomials | Polynomials of high order lose accuracy |
| Operation counts beside run times | Run time in MATLAB depends on vectorisation and the computer |
| The Kaiser order is checked and increased | The published formula is an estimate |

## Software requirements

MATLAB R2024b. The Signal Processing Toolbox is used only in tests, which are skipped if it is missing.

## Installation and execution

```matlab
% from the repository root
runAllProjects(5, 3)      % project 05 of Level-3
runAllTests(5, 3)
```

## Simulation figures

![Quantisation](figures/01_quantisation.png)
![Sampling](figures/02_sampling.png)
![Systems and convolution](figures/03_systems_convolution.png)
![FFT](figures/04_fft.png)
![Windows](figures/05_windows.png)
![Filters](figures/06_filters.png)
![Phase and poles](figures/07_phase_and_poles.png)
![Bilinear transform](figures/08_bilinear.png)
![Word length](figures/09_word_length.png)

## Numerical results

**Quantisation and reconstruction**

| Quantity | Result |
|---|---|
| SQNR at 8 / 12 / 16 bits | 49.75 / 73.97 / 98.11 dB (theory 49.93 / 74.01 / 98.09 dB) |
| Reconstruction error, signal up to 390 Hz, $`f_s`$ = 700 Hz | 36.7 % |
| The same at 800 / 1000 Hz (sinc) | 0.56 % / 0.07 % |
| The same at 1000 Hz with zero-order hold | 58.8 % |

**Transforms**

| N | DFT multiplications | Radix-2 | Radix-4 |
|---|---|---|---|
| 256 | 65 536 | 769 | 513 |
| 1024 | 1 048 576 | 4 097 | 2 817 |
| 4096 | 16 777 216 | 20 481 | 14 337 |

**Windows** (512 points)

| Window | Main lobe (bins) | Highest side lobe | Noise bandwidth (bins) |
|---|---|---|---|
| Rectangular | 2.00 | −13.3 dB | 1.00 |
| Hann | 4.01 | −31.5 dB | 1.50 |
| Hamming | 4.02 | −42.7 dB | 1.37 |
| Blackman | 6.01 | −58.1 dB | 1.73 |
| Kaiser, β = 8 | 5.48 | −58.6 dB | 1.67 |

**Three filters for the same specification**

| Filter | Order | Multiplications per sample | Pass-band delay (samples) | Attenuation |
|---|---|---|---|---|
| FIR, Kaiser window | 76 | 39 | 38.0 (constant) | 60.4 dB |
| Butterworth | 23 | 25 | 16.3 to 34.6 | 61.9 dB |
| Chebyshev I | 11 | 13 | 11.3 to 48.8 | 67.8 dB |

Full output: [`results/signal_processing_results.txt`](results/signal_processing_results.txt).

## Result interpretation

- **The sampling theorem marks a sharp border.** Between 700 and 800 Hz the sinc error falls from 37 % to 0.6 %. The remaining error comes from the finite number of samples.
- **A zero-order hold needs a much higher rate.** Its staircase causes 59 % error at 1000 Hz, mostly from its half-sample delay. This is why real converters use oversampling and a smoothing filter.
- **Radix-4 saves about 30 % of the multiplications** at N = 4096. The large step is from the DFT to any FFT (a factor of 819).
- **Zero padding does not improve resolution.** It only draws the same spectrum with more points. Two tones 6 Hz apart need a longer record.
- **The Chebyshev filter needs one third of the FIR multiplications.** Its delay varies by a factor of four within the pass band, so it changes the shape of pulses.
- **Filter structure matters more than word length.** The narrow eighth-order filter is unstable in direct form even with 32-bit coefficients. As second-order sections it works with 16 bits and 0.09 dB error.

## Verification and validation

| Check | Reference | Result |
|---|---|---|
| DFT, radix-2, radix-4 | `fft` | Relative error below 2·10⁻¹⁵ |
| Multiplication counts | Closed formulas | Equal |
| Convolutions | `conv`, FFT | Within 10⁻¹¹ |
| Impulse response | $`r^n\sin((n+1)\theta)/\sin\theta`$ | 7·10⁻¹⁶ |
| Windows, FIR filters | `hann`, `kaiser`, `fir1` … | Within 10⁻¹² |
| Butterworth, Chebyshev (4 types, 4 orders) | `butter`, `cheby1` | Coefficients within 10⁻⁹ |
| Magnitude and group delay | `freqz`, `grpdelay` | Within 10⁻⁶ |
| Minimum order | `buttord`, `cheb1ord` | Equal |
| Side lobes of rectangular and Hann | Published −13.26 and −31.47 dB | Within 0.05 dB |
| Automated tests | | 19 pass |

**A correction found by checking.** Kaiser's formula estimated order 74, but this filter reached only 59.9 dB. The main script now checks the attenuation and increases the order to 76.

## Limitations

- The FFTs accept only powers of two or four. Other lengths need mixed-radix or Bluestein algorithms.
- Round-off noise and limit cycles of fixed-point arithmetic are not simulated.
- The FIR filters use the window method, not the optimal Parks–McClellan method. An equiripple filter would need a lower order.
- The run times are for MATLAB code. They are not comparable with compiled FFT libraries.

## What I learned

- A design formula is a starting point. The finished filter must be measured against its specification.
- The FFT is not an approximation. It calculates the same sum in a better order.
- "Better" depends on the question: the filter with the fewest operations has the worst phase.
- Small rounding errors in the coefficients of a long polynomial can move its roots far away.

## Interview questions

**Why does multiplication of two DFTs give circular convolution?** The DFT treats both blocks as periodic. The end of the result wraps to its beginning. With at least $`N_1+N_2-1`$ points there is room for the full linear result.

**What is the difference between frequency resolution and bin spacing?** Resolution depends on the length of the real record. Bin spacing depends on the DFT length, which zero padding can increase.

**Why is prewarping needed?** The bilinear transform compresses the frequency axis. Without correction, a cutoff of 3000 Hz moves to 2208 Hz at 8 kHz sampling rate.

**When would you choose an FIR filter?** When the waveform must be preserved, or when guaranteed stability is more important than computing cost.

**Why are second-order sections used?** Each pair of poles depends on only two coefficients. A rounding error moves this pair slightly and does not affect the others.

## Future development

- Add an equiripple design (Parks–McClellan) and compare the order.
- Simulate fixed-point arithmetic with round-off noise.
- Implement a mixed-radix FFT for arbitrary lengths.
