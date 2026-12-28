# Project 06: Biomedical and Audio Signal Processing

**Course:** EEE 365 – Digital Signal Processing (Level-3 Term-II)

## Project overview

This project removes noise from two very different signals: an electrocardiogram (ECG) and sound. For each type of interference several methods run on the same data, and their results are measured against a known clean signal. A heartbeat detector is tested on synthetic records and on a real annotated ECG.

> **Data and safety.** The ECG used for the comparisons is **synthetic and not patient data**. One real recording (MIT-BIH record 200) is read from the MATLAB installation. All sources are listed in [`datasets/README.md`](datasets/README.md). This is educational software, not a medical device.

## Engineering problem statement

An ECG has an amplitude of about 1 mV. Breathing moves its baseline, the mains adds 50 Hz and muscles add broadband noise. A filter must remove these without changing the ST segment, because doctors use its level to recognise a heart attack. In audio the noise covers the same band as the signal, so a fixed filter cannot separate them. Which method fits which noise?

## Learning objectives

- Relate the parts of an ECG to frequency bands.
- Compare causal, zero-phase, FIR, median and adaptive filtering.
- Implement a QRS detector and evaluate it with standard measures.
- Process sound in the time–frequency plane.
- Use SNR correctly and know its limits.

## Engineering theory

**ECG.** The P wave, the QRS complex and the T wave belong to the activation of the atria, the activation of the ventricles and their recovery. QRS energy lies mainly between 5 and 15 Hz. The ST segment is almost constant and therefore contains very low frequencies.

**Interference.** Baseline wander lies below about 0.5 Hz, mains at 50 Hz and its harmonics, muscle noise above about 20 Hz.

**Zero-phase filtering.** A recorded signal can be filtered forwards and then backwards. The phase shifts cancel and the magnitude is squared. This is impossible in real time.

**Notch filter.** Zeros on the unit circle remove one frequency. Poles close to them keep the notch narrow. A very narrow notch fails if the mains frequency moves.

**Adaptive canceller.** A reference sine and cosine are scaled until the remaining power is smallest (LMS algorithm).

**Spectral noise reduction.** The signal is cut into 32 ms frames and transformed. Each frequency is attenuated according to its estimated SNR and then transformed back.

## Mathematical derivations

**Notch bandwidth.** For $`g = 1/(1+\tan(\omega_0/2Q))`$ the filter

```math
H(z) = g\,\frac{1-2\cos\omega_0z^{-1}+z^{-2}}{1-2g\cos\omega_0z^{-1}+(2g-1)z^{-2}}
```

has the −3 dB width $`f_0/Q`$.

**LMS canceller.** With $`e = x - \mathbf w^T\mathbf r`$ the gradient of $`e^2`$ gives the update

```math
\mathbf w_{n+1} = \mathbf w_n + 2\mu e_n\mathbf r_n
```

For a sine and cosine reference this is equivalent to a notch with bandwidth $`\mu f_s/\pi`$ (Widrow).

**Spectral gains.** Let $`\gamma = |X|^2/\sigma_N^2`$ be the measured SNR of one frequency in one frame:

```math
G_{sub} = \sqrt{\max(1-2/\gamma,\;0.05^2)}, \qquad G_{Wiener} = \frac{\xi}{1+\xi}
```

The Wiener gain needs the *a priori* SNR $`\xi`$. The decision-directed method averages it over time:

```math
\xi_k = 0.98\,G_{k-1}^2\gamma_{k-1} + 0.02\max(\gamma_k-1,\,0)
```

**Residual noise of subtraction.** For pure noise $`\gamma`$ is exponentially distributed. The mean remaining power is $`E[\max(\gamma-2,0)] = e^{-2}`$, that is −8.7 dB. Single random peaks survive and sound like short tones ("musical noise").

## Governing equations

```math
SNR = 10\log_{10}\frac{\sum s^2}{\sum(y-s)^2}, \qquad
Se = \frac{TP}{TP+FN}, \qquad PPV = \frac{TP}{TP+FP}
```

```math
SDNN = \operatorname{std}(RR), \qquad RMSSD = \sqrt{\operatorname{mean}(\Delta RR^2)}
```

## Variables and SI units

| Symbol | Meaning | Value or unit |
|---|---|---|
| $`f_s`$ | Sampling rate: ECG, sound | 360 Hz, 8192 Hz |
| $`Q`$ | Quality factor of the notch | 1 |
| $`\mu`$ | LMS step size | 0.004 |
| $`\gamma`$, $`\xi`$ | A posteriori and a priori SNR | 1 |
| $`TP, FN, FP`$ | Correct, missed and false beats | count |
| $`RR`$ | Interval between R waves | s |

## Assumptions and parameter selection

- The synthetic ECG consists of Gaussian waves with an R wave of 1.1 mV and an ST level of 0.1 mV. These values are my own choice within the normal range.
- Interference: baseline up to 0.6 mV, mains 0.2 mV, muscle noise 0.03 mV RMS. The noises are added linearly.
- The synthetic sound imitates vowels and consonants. It is not speech.
- The noise reduction needs 0.5 s of pure noise at the start, and the noise must not change later.
- A detected beat counts as correct within 150 ms of the annotation, as in ANSI/AAMI EC57.

## System architecture

```mermaid
flowchart LR
  E["syntheticEcg + ecgNoise"] --> F["filters<br/>high-pass, notch, FIR, median, LMS"]
  R["loadSample<br/>MIT-BIH record 200"] --> F
  F --> D["detectQrs"] --> S["scoreBeats, heartRate"]
  F --> M["snrDb, ecgFeatures"]
  A["syntheticSpeech / handel.mat"] --> T["stft"] --> G["suppressNoise<br/>gain per frequency"] --> I["istft"] --> M
```

## Implementation methodology

1. Every generator has a fixed seed, so all numbers can be repeated.
2. IIR filters run as second-order sections; `zeroPhase` extends the record at both ends to avoid transients.
3. `ecgFeatures` measures what a doctor would read: R amplitude and ST level against the PR segment.
4. `detectQrs` follows Pan and Tompkins (1985): band-pass, slope, square, moving average, two adaptive levels, T-wave test and search back.
5. `stft` and `istft` reconstruct the input exactly if nothing is changed.

| Design decision | Reason |
|---|---|
| Synthetic signals for SNR | A real record has no known clean version |
| ST error beside SNR | SNR is dominated by the QRS complex and hides ST errors |
| Two noise rules | They show the trade between distortion and residual noise |

## Software requirements

MATLAB R2024b. The Wavelet Toolbox supplies record 200, and the Signal Processing Toolbox is used in tests. Both are optional.

## Installation and execution

```matlab
% from the repository root
runAllProjects(6, 3)      % project 06 of Level-3
runAllTests(6, 3)
```

## Simulation figures

![Synthetic ECG](figures/01_synthetic_ecg.png)
![Baseline wander](figures/02_baseline.png)
![Mains interference](figures/03_mains.png)
![Complete chain](figures/04_complete_chain.png)
![QRS detection](figures/05_qrs_detection.png)
![MIT-BIH record 200](figures/06_record_200.png)
![Spectrograms](figures/07_spectrograms.png)
![Audio comparison](figures/08_audio_comparison.png)

Figures 1 to 5 show synthetic data. Figure 6 shows a real record.

## Numerical results

**Baseline wander** (synthetic)

| Method | SNR | Mean ST error |
|---|---|---|
| None | −3.0 dB | 0.053 mV |
| Butterworth 0.5 Hz, causal | 8.7 dB | 0.059 mV |
| Butterworth 0.5 Hz, zero phase | 21.1 dB | 0.007 mV |
| FIR 0.5 Hz, order 1200 | 17.7 dB | 0.009 mV |
| Two moving medians | 12.3 dB | 0.078 mV |

**Mains at exactly 50 Hz** (synthetic)

| Method | SNR | R amplitude error |
|---|---|---|
| None | 2.9 dB | 0.115 mV |
| Notch, Q = 25, causal / zero phase | 38.8 / 53.7 dB | 0.002 mV |
| Notch, Q = 5, zero phase | 43.6 dB | 0.011 mV |
| FIR band-stop, order 400 | 19.5 dB | 0.013 mV |
| Low-pass 35 Hz | 29.5 dB | 0.023 mV |
| Adaptive canceller | 41.4 dB | 0.009 mV |

**Complete chain, 0.5–40 Hz:** SNR from −3.9 dB to 19.9 dB, ST error 0.008 mV.

**QRS detection**

| Data | Sensitivity | Precision |
|---|---|---|
| Synthetic, all interference, 148 beats with 12 ectopic | 100 % | 100 % |
| Synthetic, white noise, −3 dB and better | 100 % | 100 % |
| Synthetic, white noise, −9 dB | 98.0 % | 70.2 % |
| MIT-BIH record 200, 27.8 s, 41 beats | 100 % | 100 % |

**Sound:** SNR after processing of white noise (synthetic sound)

| Method | 0 dB input | 10 dB input | 20 dB input | Residual in noise-only part |
|---|---|---|---|---|
| Low-pass 2.5 kHz (Butterworth) | 2.0 dB | 9.9 dB | 13.1 dB | −2.3 dB |
| Spectral subtraction | 6.2 dB | 14.3 dB | 22.9 dB | −10.4 dB |
| Wiener, decision-directed | 6.6 dB | 12.6 dB | 21.2 dB | −31.0 dB |

Full output: [`results/biomedical_audio_results.txt`](results/biomedical_audio_results.txt).

## Result interpretation

- **Phase matters more than magnitude for the ST segment.** The causal filter has the same cutoff as the zero-phase filter, but its ST error is as large as without any filter. A monitor that works in real time needs a lower cutoff (0.05 Hz) for ST analysis.
- **The median method is not automatically better.** In this signal the raised ST segment and the T wave are wide enough to pull the median up, so part of the ST level is removed.
- **A narrow notch is best only at exactly 50 Hz.** If the mains is 0.5 Hz off, the notch with Q = 5 keeps more than 30 dB while Q = 25 falls below 20 dB (figure 3).
- **An FIR order of 400 is too low** for a 6 Hz stop band at 360 Hz. The attenuation at 50 Hz is incomplete.
- **A fixed low-pass can make sound worse.** Above 10 dB input SNR it removes more signal than noise.
- **SNR does not tell everything.** Spectral subtraction has the better SNR, but it leaves 20 dB more noise in the noise-only part than the Wiener rule, and this residual consists of random tones.

## Verification and validation

| Check | Result |
|---|---|
| Butterworth and notch against `butter`, `iirnotch` | Within 10⁻⁹ |
| `zeroPhase` against `filtfilt` | Within 10⁻⁹ away from the ends |
| Notch bandwidth against $`f_0/Q`$ | Within 10⁻³ Hz |
| LMS bandwidth against Widrow's formula | Within 2 % |
| STFT and inverse, three hop sizes | Reconstruction within 10⁻¹² |
| STFT against `spectrogram` | Within 10⁻¹⁰ |
| Detector with inverted or scaled ECG | Same beats |
| Record 200 against cardiologists' annotations | 41 of 41 beats, no false beat |
| Automated tests | 19 pass |

## Limitations

- One real record of 28 s is far too little to judge a detector. A serious evaluation needs all 48 records of the database.
- The synthetic noise is stationary and simple. Real electrode movement contains jumps that no linear filter removes.
- Zero-phase filtering and the detector need the complete record. They do not run in real time.
- No listening test was made. Statements about sound quality rest on measurements and on the literature.

## What I learned

- The best filter depends on what the user reads from the signal, not only on SNR.
- A filter must be tested on the clean signal too. This shows the damage it does.
- Synthetic data allow exact measurement, and real data show whether the assumptions hold. Both are needed.
- Every data source and every synthetic signal must be labelled.

## Interview questions

**Why is a 0.5 Hz high-pass dangerous for ST analysis?** The ST segment is nearly constant, so it contains frequencies below 0.5 Hz. A causal filter shifts them in time and lowers or raises the segment.

**Why are the band limits 5 and 15 Hz used for QRS detection?** The QRS complex has most energy there. P and T waves lie lower and muscle noise higher.

**What is the difference between sensitivity and precision?** Sensitivity is the share of real beats that were found. Precision is the share of detections that were real beats.

**Why is the noisy phase kept in spectral subtraction?** The noise estimate gives only a mean power, not a phase. The ear is also less sensitive to errors of phase than of magnitude.

**When is an adaptive filter better than a notch?** When the interference has a reference signal whose frequency changes. The filter then follows the reference.

## Future development

- Evaluate the detector on the complete MIT-BIH database.
- Track the mains frequency and move the notch with it.
- Estimate the noise continuously instead of from a noise-only start.
