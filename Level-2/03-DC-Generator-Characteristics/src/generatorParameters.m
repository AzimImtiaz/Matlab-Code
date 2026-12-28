function g = generatorParameters()
%GENERATORPARAMETERS  Illustrative 10 kW, 230 V, 1500 rpm DC generator (SI units).
%   The values are typical for this size but do not describe a real machine.
%   Open-circuit characteristic at rated speed (Froehlich curve + residual):
%       E(If) = Er + a*If/(b + If)
g.P  = 10e3;            % rated output                         [W]
g.V  = 230;             % rated terminal voltage               [V]
g.I  = g.P/g.V;         % rated load current                   [A]
g.n0 = 1500;            % speed of the characteristic          [rpm]
g.Er = 8;               % residual voltage                     [V]
g.a  = 340;             % saturation voltage above residual    [V]
g.b  = 0.9;             % field current at half of a           [A]
g.Ra = 0.25;            % armature + brush resistance          [ohm]
g.Rs = 0.05;            % series-field resistance (compound)   [ohm]
g.Rf = 115;             % shunt-field circuit resistance       [ohm]
g.Lf = 30;              % unsaturated field inductance         [H]
g.kAR = 0.003;          % armature reaction, equivalent loss of field
                        % current per ampere of armature current [A/A]
end
