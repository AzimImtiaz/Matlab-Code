function m = motorData()
%MOTORDATA  80 hp, 480 V, 60 Hz, six-pole, delta-connected synchronous motor.
%   Voltages and currents are PER PHASE. Values from synchronous machine
%   example 4 of the ECE 3600 notes of A. Stolp, University of Utah.
m.V  = 480;             % phase voltage (delta: equals line voltage) [V rms]
m.f  = 60;  m.p = 3;    % frequency [Hz], pole pairs
m.Xs = 4.544;           % synchronous reactance   [ohm/phase]
m.E  = 520;             % excitation voltage at unity power factor [V]
m.Pshaft = 80*745.7;    % output                  [W]
m.Pmech  = 5*745.7;     % mechanical losses       [W]
m.J  = 5;               % motor and load inertia  [kg m^2] (ASSUMED)
end
