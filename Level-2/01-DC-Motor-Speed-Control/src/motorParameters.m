function p = motorParameters()
%MOTORPARAMETERS  5 HP, 240 V, 1750 rpm separately excited DC motor (SI units).
%   Electrical and mechanical constants are those of preset 01
%   ("5HP 240V 1750RPM Field:300V") of the Simscape Electrical DC Machine
%   block. Everything under "Derived" follows from them.

% Nameplate
p.Vrated = 240;                     % armature voltage            [V]
p.Vf     = 300;                     % field voltage               [V]
p.Prated = 5*745.7;                 % shaft power, 5 HP           [W]
p.wRated = 1750*2*pi/60;            % shaft speed                 [rad/s]

% Electrical
p.Ra  = 2.581;                      % armature resistance         [ohm]
p.La  = 0.028;                      % armature inductance         [H]
p.Rf  = 281.2;                      % field resistance            [ohm]
p.Laf = 0.9483;                     % field-armature mutual ind.  [H]

% Mechanical
p.J  = 0.02215;                     % rotor inertia               [kg m^2]
p.B  = 0.002953;                    % viscous friction            [N m s/rad]
p.Tf = 0.5161;                      % Coulomb friction            [N m]
p.wSmooth = 0.1;                    % sign(w) -> tanh(w/wSmooth)  [rad/s]

% Derived
p.If     = p.Vf/p.Rf;               % steady field current        [A]
p.K      = p.Laf*p.If;              % EMF and torque constant     [V s/rad = N m/A]
p.Trated = p.Prated/p.wRated;       % shaft torque                [N m]
p.Irated = (p.Trated + p.Tf + p.B*p.wRated)/p.K;   % armature     [A]
end
