function p = circuitData()
%CIRCUITDATA  Component values of all circuits in this project (SI units).
p.Vt = 0.025865;                % thermal voltage at 27 degC          [V]
p.Is = 5e-9;                    % diode saturation current            [A]
p.n  = 1.8;                     % emission coefficient; with Is it gives
                                % 0.89 V at 1 A, typical of a 1 A silicon rectifier
p.f  = 50;                      % mains frequency                     [Hz]
p.Vm = 12*sqrt(2);              % transformer secondary, 12 V rms     [V peak]
p.Rs = 0.5;                     % winding resistance                  [ohm]
p.RL = 100;                     % load of the unfiltered rectifiers   [ohm]

p.clip = struct('Vm', 10, 'R', 1e3, 'high', 5, 'low', 3);       % clipper
p.clamp = struct('Vm', 5, 'Rs', 50, 'C', 10e-6, 'RL', 100e3);   % clamper

% Regulated supply: 5.1 V Zener (1N4733A: 5.1 V at 49 mA, 7 ohm)
p.C  = 470e-6;                  % reservoir capacitor                 [F]
p.rz = 7;                       % Zener slope resistance              [ohm]
p.Vz0 = 5.1 - 0.049*p.rz;       % breakdown voltage at zero current   [V]
p.PzMax = 1;                    % Zener power rating                  [W]
p.ILmax = 0.040;                % largest load current                [A]
p.IzMin = 0.005;                % current needed to stay in breakdown [A]
end
