function s = converterSpec()
%CONVERTERSPEC  Common data of the five DC-DC converters (assumed typical values).
%   Synchronous switching is not used: the second switch is a real diode.
s.Vin = 24;                 % source voltage                     [V]
s.fsw = 100e3;              % switching frequency                [Hz]
s.L  = 100e-6;              % (first) inductor                   [H]
s.L2 = 100e-6;              % second inductor, Cuk and SEPIC     [H]
s.C1 = 22e-6;               % coupling capacitor, Cuk and SEPIC  [F]
s.C  = 100e-6;              % output capacitor                   [F]
s.R  = 10;                  % load                               [ohm]
s.rL = 0.05;                % resistance of each inductor        [ohm]
s.Ron = 0.03;               % MOSFET on-resistance               [ohm]
s.Vd = 0.5;                 % Schottky diode threshold           [V]
s.rd = 0.02;                % Schottky diode slope resistance    [ohm]
s.tr = 30e-9;  s.tf = 30e-9;    % MOSFET current/voltage overlap times [s]
end
