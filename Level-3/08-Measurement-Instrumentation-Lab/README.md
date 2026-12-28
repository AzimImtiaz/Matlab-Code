# Project 08: Measurement and Instrumentation Laboratory

**Course:** EEE 353 – Measurement and Instrumentation (Level-3 Term-I)

## Project overview

This project is a virtual instrumentation laboratory. It models sensors, meters, instrument transformers, an oscilloscope, amplifiers and converters, including their errors. It then does what a laboratory must do with every result: calibrate the instrument and state an uncertainty. A small app shows a complete temperature channel, and the main script writes a measurement report.

> All measurements are **simulated**. The report contains no data from real devices.

## Engineering problem statement

A display shows 100.25 °C. How much of this number can be trusted? The answer depends on the sensor, the wires, the amplifier, 50 Hz pick-up, the converter and the calibration. An engineer must know which part dominates and which improvement is worth the money.

## Learning objectives

- Calculate sensor characteristics from international standards.
- Explain loading, waveform, ratio and phase errors of meters.
- Relate the errors of ADCs and DACs to their components.
- Separate offset, gain, linearity, hysteresis and repeatability.
- Prepare an uncertainty budget and check it by Monte Carlo simulation.

## Engineering theory

**Static characteristics.** *Accuracy* is the closeness to the true value, *precision* the closeness of repeated readings. *Sensitivity* is output change per input change, *resolution* the smallest visible change. *Hysteresis* means that the output depends on the direction from which a value is reached.

**Sensors.** A Pt100 changes its resistance almost linearly. A thermocouple measures only a temperature *difference*, so the terminal temperature must be added. A strain gauge changes its resistance by parts per thousand and needs a bridge.

**Meters.** A voltmeter is a resistor in parallel with the circuit. A simple AC meter rectifies and averages, and its scale is correct only for sine waves.

**Instrument transformers.** The core of a CT takes part of the current. This produces a ratio error and a phase error. The phase error is most harmful for power at low power factor.

**Converters.** A successive-approximation ADC tests one bit after another against a DAC. A dual-slope ADC integrates over 20 ms, so a 50 Hz disturbance averages to zero.

**Uncertainty.** The GUM (Guide to the Expression of Uncertainty in Measurement) describes each input by a standard uncertainty and combines them through sensitivities.

## Mathematical derivations

**Quarter bridge.** With $`R_1 = R(1+k\varepsilon)`$ and three equal resistors,

```math
\frac{V}{V_s} = \frac{1+k\varepsilon}{2+k\varepsilon}-\frac12 = \frac{k\varepsilon}{4}\cdot\frac{1}{1+k\varepsilon/2}
```

It is slightly nonlinear. With two or four gauges the denominators become constant, and equal heating of the gauges cancels.

**CMRR of the instrumentation amplifier.** The first stage amplifies only the difference by $`G = 1+2R_1/R_g`$. If one resistor of the second stage has the error $`\delta`$, the common-mode gain is $`\delta/(2+\delta)`$, so

```math
CMRR \approx \frac{2G}{\delta}
```

**Jitter.** A sampling time error $`\sigma_t`$ multiplied by the slope of a sine gives

```math
SNR = -20\log_{10}(2\pi f\sigma_t)
```

**Dual slope.** The mean of a sine of frequency $`f`$ over the time $`T`$ is proportional to $`\frac{\sin\pi fT}{\pi fT}`$, which is zero for $`f = n/T`$.

**Combined uncertainty** for $`y=f(x_1,\ldots,x_n)`$ with independent inputs:

```math
u_c^2 = \sum\left(\frac{\partial f}{\partial x_i}\right)^2u_i^2, \qquad
\nu_{eff} = \frac{u_c^4}{\sum c_i^4u_i^4/\nu_i}, \qquad U = k\,u_c
```

## Governing equations

```math
R(T) = R_0\left[1+AT+BT^2+C(T-100)T^3\right]\ (C=0 \text{ for } T\ge0), \qquad
R_{NTC} = R_{25}e^{\beta(1/T-1/T_{25})}
```

```math
P = \frac1N\sum v_ni_n, \qquad ENOB = \frac{SINAD-1.76}{6.02}, \qquad
INL_k = \frac{V_k-V_0}{V_{LSB}}-k
```

## Variables and SI units

| Symbol | Meaning | Unit |
|---|---|---|
| $`R`$, $`T`$ | Resistance, temperature | Ω, °C (K in the NTC equation) |
| $`k`$, $`\varepsilon`$ | Gauge factor, strain. In uncertainty: coverage factor | 1 |
| $`\delta`$ | Relative resistor error | 1 |
| $`\sigma_t`$ | RMS sampling jitter | s |
| $`u_i`$, $`u_c`$, $`U`$ | Standard, combined and expanded uncertainty | unit of the quantity |
| $`\nu`$ | Degrees of freedom | 1 |
| DNL, INL | Differential and integral nonlinearity | LSB |

## Assumptions and parameter selection

- Pt100 coefficients are from IEC 60751 and type K coefficients from the NIST ITS-90 tables.
- Error values of the pressure sensor, the transformer impedances and the amplifier offsets are my own typical values, not data of a product.
- Hysteresis is a simple play (dead band) of constant width.
- The CT and PT have linear cores, so their errors do not depend on the primary current.
- Input uncertainties in the power example are assumed specification limits, treated as uniform distributions.

## System architecture

```mermaid
flowchart LR
  S["sensors<br/>Pt100, type K, NTC, bridge,<br/>LVDT, pressure, proximity"] --> A["instrumentationAmplifier"]
  A --> H["sampleHold"] --> D["adcConvert<br/>SAR, dual slope"]
  L["dacLevels<br/>R-2R ladder"] --> D
  D --> C["calibrate"] --> U["uncertaintyBudget<br/>monteCarlo"] --> R["measurement report"]
  M["meters: voltmeter, true RMS,<br/>wattmeter, CT, PT, oscilloscope"] --> U
```

## Implementation methodology

1. Each device is one function with physical inputs and outputs.
2. `dacLevels` reduces a ladder of random resistors step by step (Thevenin) and returns every output level.
3. `adcConvert` uses these levels, so resistor errors of the DAC appear in the ADC.
4. `calibrate` fits a line or parabola and also returns the uncertainty of the fit.
5. `measurementChain` joins sensor, wires, amplifier, noise, ADC and linearisation. `measurementApp` puts controls on it.

| Design decision | Reason |
|---|---|
| Calibration is judged with new data | The residuals of the fit are too optimistic |
| GUM and Monte Carlo together | They are independent methods for the same number |
| A programmatic app instead of an `.mlapp` file | The code can be read, compared and tested |

## Software requirements

MATLAB R2024b. No toolbox is needed. The app needs a graphical MATLAB session.

## Installation and execution

```matlab
% from the repository root
runAllProjects(8, 3)      % project 08 of Level-3, writes the report
runAllTests(8, 3)

measurementApp            % interactive instrument (src on the path)
```

## Simulation figures

![Temperature sensors](figures/01_temperature_sensors.png)
![Mechanical sensors](figures/02_mechanical_sensors.png)
![Meters](figures/03_meters.png)
![Instrument transformers](figures/04_power_transformers.png)
![Oscilloscope](figures/05_oscilloscope.png)
![Signal conditioning](figures/06_signal_conditioning.png)
![Converters](figures/07_converters.png)
![Calibration](figures/08_calibration.png)
![Virtual instrument](figures/09_virtual_instrument.png)
![App](figures/10_app.png)

The last picture is a screenshot of `measurementApp`, taken by the main script.

## Numerical results

**Sensors and meters**

| Case | Result |
|---|---|
| Type K, hot junction 500 °C, terminals 25 °C, no correction | 476.5 °C shown |
| Quarter bridge, 0.2 % heating, no strain | 2.5 mV, as much as 950 µm/m of strain |
| Half and full bridge, same heating | 0 mV |
| Voltage at 100 kΩ, moving coil / digital meter | −20 % / −0.5 % error |
| Average-responding meter, square wave / dimmer at 90° / 10 % pulse | +11.1 % / −29.3 % / −64.9 % |
| CT and PT at 15 VA, power error at pf 1.0 / 0.1 | −0.94 % / +3.68 % |
| 1 ns edge on a 100 MHz oscilloscope | 3.73 ns shown |

**Converters** (8 bits, R-2R ladder)

| Resistor tolerance (σ) | Largest DNL | Largest INL | Monotonic | ENOB |
|---|---|---|---|---|
| ideal | 0 LSB | 0 LSB | yes | 7.94 |
| 0.1 % | 0.23 LSB | 0.13 LSB | yes | 7.91 |
| 1 % | 2.32 LSB | 1.33 LSB | no | 6.70 |

**Pressure sensor, largest error on 0–10 bar:** 0.265 bar uncalibrated, 0.058 bar with a line, 0.035 bar with a parabola.

**DC power:** $`P = (120.60 \pm 0.27)`$ W with $`k = 1.96`$. Monte Carlo gives ±0.27 W.

**Pt100 channel at 100 °C, 200 readings**

| Settings | Mean error | Standard deviation |
|---|---|---|
| 2 wires, 1 sample, 12 bits | 1.95 K | 3.00 K |
| 4 wires, 1 sample, 12 bits | −0.16 K | 3.00 K |
| 4 wires, 20 samples, 12 bits | 0.25 K | 0.08 K |
| 4 wires, 100 samples, 16 bits | 0.26 K | 0.03 K |

Calibration at four points lowers the largest error from 0.335 K to 0.013 K (10–290 °C).

Full output: [`results/instrumentation_results.txt`](results/instrumentation_results.txt). Generated report: [`results/measurement_report.md`](results/measurement_report.md).

## Result interpretation

- **Averaging and calibration solve different problems.** Averaging lowers the scatter but leaves the mean error at 0.25 K. Calibration removes the mean error but not the scatter.
- **Twenty samples are not an arbitrary number.** At 1 kHz they cover exactly one mains period, so the 50 Hz pick-up cancels. Ten samples would be far worse than expected from $`1/\sqrt n`$.
- **More ADC bits help only after the other errors are small.** From 12 to 16 bits the mean error does not change.
- **A half bridge is worth more than its double sensitivity**, because it also cancels temperature.
- **The most significant bit is critical in an R-2R ladder.** At code 128 all bits change. With 1 % resistors the output falls instead of rising.
- **Hysteresis limits the calibration.** No curve can correct it, because one reading belongs to two pressures. The remaining 0.035 bar is mainly hysteresis and noise.
- **In the power budget three sources are of similar size.** Improving only the voltmeter would lower the uncertainty by about 20 %.

## Verification and validation

| Check | Reference | Result |
|---|---|---|
| Pt100 at seven temperatures | IEC 60751 table | Within 0.005 Ω |
| Type K at seven temperatures | NIST table | Within 0.6 µV |
| R-2R ladder with 5 % resistors | Nodal analysis | Within 10⁻¹² |
| ENOB of ideal 8, 10, 12-bit ADCs | Word length | Within 0.08 bit |
| Jitter SNR | Formula | 44.0 dB in both |
| Calibration and its uncertainty | `polyfit`, `polyval` | Within 10⁻⁹ |
| Coverage factor for 9 degrees of freedom | Student table: 2.262 | Equal |
| GUM uncertainty | Monte Carlo, 4·10⁵ trials | 0.1399 W and 0.1398 W |
| Automated tests | | 22 pass |

## Limitations

- Sensor dynamics, self-heating of the Pt100 and drift over time are not modelled.
- Real CTs have a nonlinear core, and their errors grow at small currents.
- The oscilloscope has a first-order response. The square-root rule for rise times then deviates by up to 7 %.
- The uncertainty budget assumes independent inputs. If two values come from the same instrument, their correlation must be included.
- The measured repeatability includes the first pressure cycle, in which the hysteresis starts from a different state. Real calibrations use preload cycles.

## What I learned

- A number without an uncertainty is not a complete measurement result.
- The best improvement is found in the budget, not by buying the most expensive ADC.
- Many errors are systematic and stay after a thousand readings.
- Standard tables are the best test for a sensor model.

## Interview questions

**What is the difference between accuracy and precision?** Precision describes scatter, accuracy describes the distance from the true value. A precise instrument can be wrong by a constant amount.

**Why does a Pt100 need four wires?** The current flows in two wires and the voltage is measured with the other two. Almost no current flows there, so lead resistance has no effect.

**Why must a CT secondary never be open?** The primary current then magnetises the core alone. The flux saturates and dangerous voltage peaks appear.

**When is a dual-slope ADC used?** In multimeters. It is slow but very accurate, and it rejects the mains frequency.

**What does k = 2 mean?** The interval of two standard uncertainties contains the true value with about 95 % probability if the distribution is normal.

## Future development

- Add sensor dynamics and measure step responses.
- Include correlation between inputs in the uncertainty budget.
- Connect the app to a real data acquisition board.
