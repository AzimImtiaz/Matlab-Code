# Level-3 (Third-Year) projects

MATLAB and Simulink projects based on the Level-3 Term-I and Term-II EEE syllabus. Each project derives its equations, implements them in MATLAB, and checks the result against an independent answer.

| # | Project | Course | Main methods |
|---|---|---|---|
| 01 | [Control System Analyzer](01-Control-System-Analyzer) | EEE 359 | Mason's rule, Routh array, root locus, Bode and Nyquist, compensators, PID tuning, Simulink |
| 02 | [Power Electronics Laboratory](02-Power-Electronics-Laboratory) | EEE 361 | Switch-by-switch solution of five DC-DC converters, controlled rectifiers and inverters, losses, harmonics, Simulink |
| 03 | [Solar PV System with MPPT](03-Solar-PV-MPPT) | EEE 361 | Data-sheet fit, partial shading, P&O, incremental conductance, particle swarm, Simulink |
| 04 | [8086 Microprocessor Simulator](04-8086-Microprocessor-Simulator) | EEE 363 | Assembler and processor for an 8086 subset, flags, bus cycles, 8255, 8259, 8253, UART frames |
| 05 | [Digital Signal Processing Toolkit](05-Digital-Signal-Processing) | EEE 365 | Quantisation, convolution, radix-2 and radix-4 FFT, windows, FIR and IIR design |
| 06 | [Biomedical and Audio Signal Processing](06-Biomedical-Audio-Signal-Processing) | EEE 365 | ECG noise removal, heartbeat detection, LMS canceller, short-time Fourier transform, noise suppression |
| 07 | [Digital Electronics Laboratory](07-Digital-Electronics-Laboratory) | EEE 351 | Logic minimisation, gate simulation with delays, flip-flops, counters, traffic light controller |
| 08 | [Measurement and Instrumentation Laboratory](08-Measurement-Instrumentation-Lab) | EEE 353 | Sensors, meters, CT and PT, ADC and DAC, calibration, uncertainty budget, app |
| 09 | [Transmission and Distribution Analyzer](09-Transmission-Distribution-Analyzer) | EEE 357 | Line parameters, ABCD models, compensation, 33-bus load flow, sag and tension, insulators |
| 10 | [Antenna Design Simulator](10-Antenna-Design-Simulator) | EEE 355 | Dipoles, arrays, tapers, directivity, mutual impedance, polarisation, microstrip patch |
| 11 | [Microwave and Smith Chart Analyzer](11-Microwave-Smith-Chart-Analyzer) | EEE 355 | Line constants, reflection, Smith chart, quarter-wave and stub matching, bounce diagram |
| 12 | [Semiconductor Device Laboratory](12-Semiconductor-Device-Laboratory) | EEE 369 | Fermi level, Poisson solver, diode, BJT, MOSFET, HBT, tunnelling diode, LED, solar cell |

Each project has a README, code in `src/`, automated tests in `tests/`, and generated output in `figures/` and `results/`. Projects 01 to 03 also contain Simulink models, which are built by scripts. The plotting and logging helpers are shared with Level-1 (`Level-1/common`).

## Running the projects

```matlab
% from the repository root
runAllProjects([], 3)   % regenerate every Level-3 figure and result
runAllProjects(9, 3)    % one project
runAllTests([], 3)      % all Level-3 tests
```

The projects were developed and tested in MATLAB R2024b. Most of them need no toolbox. Toolbox functions are used as independent references, and these tests are skipped if the toolbox is not installed. Each README lists what the project needs.

## Limits of this collection

- All results are simulations. Nothing has been compared with laboratory measurements.
- Most signals are synthetic. The only real recordings are an annotated ECG (MIT-BIH record 200) and a music clip (`handel.mat`), both in Project 06.
- The models are for education. The Limitations section of each README lists what is left out.
- EEE 367 (Electronic Communication) has no Level-3 project. AM systems are covered in [Level-2 Project 06](../Level-2/06-AM-Communication-System).
