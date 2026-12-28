# Project 06: AM Communication System with Noise

**Course:** EEE 237 – Signals and Systems (Level-2)

## Project overview

This project simulates a complete analogue radio link: a message, a modulator, a noisy channel and a receiver. It compares ordinary AM, double-sideband (DSB) and single-sideband (SSB) modulation at the same received power. It also designs the diode detector used in simple receivers.

## Engineering problem statement

Ordinary AM wastes most of its power on a carrier that holds no information, yet broadcasting still uses it. The reason is the receiver: AM needs only a diode, a capacitor and a resistor. This project measures what that simplicity costs in power and noise.

## Objectives

- Generate AM, DSB and SSB signals and compare bandwidth and power.
- Choose the time constant of a diode detector.
- Show the effect of a phase error in the receiver's carrier.
- Measure output signal-to-noise ratio (SNR) and compare it with theory.
- Show the threshold effect of envelope detection.

## Relevant theory

**Modulation** moves a message to a high frequency by multiplying it with a carrier. The spectrum appears on both sides of the carrier as two sidebands.

**Three types.** AM sends the carrier and both sidebands. DSB leaves out the carrier. SSB sends one sideband only, since both contain the same information.

**Coherent detection** multiplies the signal by a local carrier and keeps the low frequencies. The local carrier must have the right phase.

**Envelope detection** follows the peaks of the signal. It needs no local carrier, but works only if the envelope $1 + \mu m(t)$ never becomes negative, so $\mu|m| \le 1$.

## Mathematical derivations

**AM power.** With $s = (1 + \mu m)\cos\omega_ct$, the total power is $\tfrac12(1 + \mu^2P_m)$. The share in the sidebands is

```math
\eta = \frac{\mu^2P_m}{1 + \mu^2P_m}
```

For a single tone, $P_m = 1/2$ and full modulation gives only 33 %. Speech has high peaks and low average power, so it does worse.

**SSB.** With the Hilbert transform $\hat m$ (every component delayed by 90°), one sideband cancels:

```math
s = m\cos\omega_ct - \hat m\sin\omega_ct
```

**Phase error.** Multiplying by $2\cos(\omega_ct + \varphi)$ and filtering gives $m\cos\varphi$ for DSB and $m\cos\varphi + \hat m\sin\varphi$ for SSB. DSB fades and vanishes at 90°. SSB keeps its power but its waveform changes.

**Diode detector.** The capacitor discharges as $e^{-t/RC}$. It must fall at least as fast as the envelope $1 + \mu\cos\omega_mt$. The worst point satisfies $\cos\omega_mt = -\mu$, which gives

```math
RC \le \frac{\sqrt{1 - \mu^2}}{\omega_m\mu}
```

**Output SNR.** Let $\gamma = S/(N_0W)$ be received power over noise in the message bandwidth. After coherent detection

```math
SNR_{DSB} = SNR_{SSB} = \gamma, \qquad SNR_{AM} = \eta\,\gamma
```

DSB collects noise from twice the bandwidth, but its two sidebands add in phase while the noise does not. The two effects cancel, so it equals SSB.

## Governing equations

The channel adds white noise with two-sided density $N_0/2$. Sampled at $f_s$, its variance is $N_0f_s/2$. The receiver first passes it through a filter as wide as the signal.

## Assumptions and parameter selection

| Quantity | Value | Reason |
|---|---|---|
| Message | Tones at 400, 1100, 2700 Hz | Inside the 3.4 kHz telephone band |
| Carrier | 20 kHz, sampled at 200 kHz | Low, so that simulation is quick; the noise results do not depend on it |
| Modulation index | 0.8 | Leaves a margin before overmodulation |
| Detector frequency | 455 kHz | Usual intermediate frequency of AM receivers |
| Noise test length | 1 s | Statistical error near 0.1 dB |

- Filters are ideal, and the diode has no voltage drop.
- The channel has no fading, distortion or interference.

## Methodology

1. `testMessage` and `modulate` create the transmitted signals.
2. `coherentDetector`, `envelopeDetector` and `diodeDetector` recover the message.
3. `largestTimeConstant` gives the clipping limit.
4. `simulateLink` adds noise at a chosen $\gamma$ and filters it as a receiver would.
5. `measureSNR` separates message and noise by projecting the output on the known message.
6. `figureOfMerit` gives the theoretical value.

### Design decisions

| Decision | Reason |
|---|---|
| Compare at equal received power | Otherwise AM looks good only because it transmits more |
| SNR by projection | Works without knowing the gain of the detector |
| Whole cycles in every window | FFT filters are then exact, with no leakage |
| Fixed random seed | Every run gives the same numbers |

## Software requirements

MATLAB R2024b, no toolboxes.

## Installation and execution

```matlab
% from the repository root
runAllProjects(6, 2)     % project 06 of Level-2
runAllTests(6, 2)
```

## Simulation graphs

![Modulation](figures/01_modulation.png)
![Diode detector](figures/02_diode_detector.png)
![Noise performance](figures/03_noise.png)

## Numerical results

| Type | Bandwidth | Power that carries information |
|---|---|---|
| AM, µ = 0.8 | 6.8 kHz | 11 % |
| DSB | 6.8 kHz | 100 % |
| SSB | 3.4 kHz | 100 % |

| $\gamma$ | DSB | SSB | AM, coherent | AM, envelope |
|---|---|---|---|---|
| 0 dB | 0.0 dB | 0.0 dB | −9.6 dB | −12.5 dB |
| 10 dB | 9.9 dB | 9.9 dB | 0.5 dB | 0.0 dB |
| 30 dB | 30.0 dB | 29.9 dB | 20.3 dB | 20.3 dB |

AM needs **9.6 dB more power** (9 times) for the same quality with this message. Above about 5 dB, the envelope detector is within 1 dB of the coherent one.

**Diode detector.** For a 1 kHz tone, the limit is 119 µs. The error is also smallest there, at 1.2 % of the carrier. For the full 3.4 kHz band the limit falls to 35 µs.

Full output: [`results/am_results.txt`](results/am_results.txt).

## Verification and validation

| Check | Result |
|---|---|
| Spectrum with one tone | Three lines: 0.4, 1, 0.4, as calculated |
| Tone efficiency | Equals $\mu^2/(2 + \mu^2)$ |
| Noise-free recovery, all types | Equal to the message to 9 digits |
| Phase error of 60° | DSB output is exactly half; SSB follows its formula |
| Output SNR at 30 dB | Within 0.3 dB of theory for all types |
| Clipping limit | Detector follows at 0.98 of the limit and fails at 1.3 |
| Automated tests | 10 pass |

## Limitations

- Ideal filters. Real SSB filters need a gap between the carrier and the message.
- The carrier frequency of the receiver is exact; only its phase may be wrong.
- No automatic gain control, fading or non-linear amplifiers.

## What I learned

- AM moves the cost from millions of receivers to one transmitter. That is why it suits broadcasting.
- At equal received power, SSB has no noise advantage over DSB. Its advantage is bandwidth.
- Below the threshold, the envelope detector multiplies noise and message together. The message is then lost, not only noisy.

## Interview questions

**Why can an envelope detector not receive DSB?** Its envelope is $|m|$, so negative parts are folded up and the message is distorted.

**What happens if the detector capacitor is too large?** The voltage cannot follow a falling envelope, which is called diagonal clipping. If it is too small, carrier ripple appears at the output.

**Why does a receiver need a filter before the detector?** Noise power grows with bandwidth. The filter admits only the noise that shares the band with the signal.

**How does a real receiver obtain the carrier phase?** DSB receivers use a phase-locked or Costas loop, or the transmitter sends a weak pilot carrier.

## Possible future improvements

- Add a Costas loop to recover the carrier.
- Add frequency modulation and compare its threshold.
- Use recorded speech as the message.
