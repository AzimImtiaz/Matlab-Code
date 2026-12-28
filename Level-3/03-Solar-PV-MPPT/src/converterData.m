function b = converterData()
%CONVERTERDATA  Boost converter between a four-module string and a 200 V bus.
%   Assumed design values. The bus voltage is held constant by the inverter.
b.modules = 4;
b.Vbus = 200;               % DC bus                                   [V]
b.L = 2e-3;                 % inductor                                 [H]
b.C = 47e-6;                % input capacitor                          [F]
b.rL = 0.1;                 % inductor resistance                      [ohm]
b.Vd = 0.8;                 % diode voltage                            [V]
b.Ron = 0.05;               % MOSFET on-resistance                     [ohm]
b.fsw = 20e3;               % switching frequency                      [Hz]
b.tau = 2.5e-3;             % measurement filter time constant         [s]
b.Ts = 20e-3;               % tracker sampling time                    [s]
b.dD = 0.01;                % duty-cycle step                          [-]
b.range = [0.05 0.90];      % permitted duty cycle
b.D0 = 0.30;                % duty cycle at power-up
b.iMin = 0.05;              % below this current the string is at open circuit [A]
end
