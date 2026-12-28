# Level-2 (Second-Year) projects

MATLAB and Simulink projects based on the Level-2 Term-I and Term-II EEE syllabus. Each project derives its equations, implements them in MATLAB, and checks the result against an independent answer.

| # | Project | Course | Main methods |
|---|---|---|---|
| 01 | [DC Motor Modelling and Speed Control](01-DC-Motor-Speed-Control) | EEE 233 | State equations, starter design, cascaded PI control, braking, Simulink |
| 02 | [Single-Phase Transformer Analysis](02-Single-Phase-Transformer) | EEE 233 | Test-based equivalent circuit, regulation, efficiency, inrush current, Simulink |
| 03 | [DC Generator Characteristics](03-DC-Generator-Characteristics) | EEE 233 | Self-excitation, critical resistance and speed, armature reaction, compounding, Simulink |
| 04 | [Diode Circuits and Zener-Regulated Supply](04-Diode-Circuits) | EEE 235 | Exact diode solution, rectifiers, reservoir capacitor, Zener design, clipper, clamper, LTspice check |
| 05 | [Signals and Systems: Convolution to Sampling](05-Signals-and-Systems) | EEE 237 | LTI tests, convolution, Laplace, frequency response, aliasing, sampling-rate design, reconstruction |
| 06 | [AM Communication System with Noise](06-AM-Communication-System) | EEE 237 | AM, DSB, SSB, coherent and envelope detection, diode detector design, output SNR, threshold |
| 07 | [Electrostatic Field Solver](07-Electrostatic-Field-Solver) | EEE 241 | Laplace and Poisson equations, finite volumes, SOR, capacitance, fringing field, method of moments |
| 08 | [Three-Phase Induction Motor](08-Three-Phase-Induction-Motor) | EEE 243 | Equivalent circuit, pull-out torque, standard tests, starting, V/f control, two-axis transient |
| 09 | [Synchronous Machine](09-Synchronous-Machine) | EEE 243 | Open- and short-circuit tests, EMF, MMF and Potier regulation, V-curves, two-axis theory, equal-area criterion |
| 10 | [Op-Amp and Active Filter Design](10-Op-Amp-and-Active-Filters) | EEE 245 | Gain-bandwidth product, slew rate, Butterworth and Chebyshev design, Sallen-Key, tolerance yield, LTspice |
| 11 | [Feedback Stability and Oscillators](11-Feedback-Stability-and-Oscillators) | EEE 245 | Phase margin, Miller compensation, capacitive load, Wien-bridge oscillator, describing function, LTspice |
| 12 | [Transformer Design Optimiser](12-Transformer-Design-Optimiser) | EEE 240 | Output equation, stepped core, leakage reactance, complete search, lifetime cost, sensitivity |

Each project has a README, code in `src/`, automated tests in `tests/`, and generated output in `figures/` and `results/`. The plotting and logging helpers are shared with Level-1 (`Level-1/common`).
