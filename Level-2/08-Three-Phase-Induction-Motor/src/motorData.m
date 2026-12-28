function m = motorData()
%MOTORDATA  20 hp, 480 V, 60 Hz, four-pole, star-connected motor (SI units).
%   Circuit values are those of induction motor example 4 in the ECE 3600
%   notes of A. Stolp, University of Utah, whose answers are used in the tests.
m.V  = 480;             % line-to-line voltage            [V rms]
m.f  = 60;              % frequency                       [Hz]
m.p  = 2;               % pole PAIRS
m.R1 = 1.0;             % stator resistance               [ohm/phase]
m.X1 = 2.0;             % stator leakage reactance        [ohm/phase]
m.R2 = 0.6;             % rotor resistance, stator side   [ohm/phase]
m.X2 = 2.0;             % rotor leakage reactance         [ohm/phase]
m.Xm = 75;              % magnetising reactance           [ohm/phase]
m.Prot = 300;           % friction and windage            [W]
m.sFull = 0.06;         % slip at full load
m.J  = 0.12;            % motor and load inertia (ASSUMED) [kg m^2]
end
