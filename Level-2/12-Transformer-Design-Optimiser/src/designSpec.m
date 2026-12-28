function s = designSpec()
%DESIGNSPEC  25 kVA, 11 kV / 240 V, 50 Hz single-phase oil-immersed transformer.
%   SI units. Material data, clearances and prices are ASSUMED typical values.
s.S = 25e3;  s.V1 = 11e3;  s.V2 = 240;  s.f = 50;

% Core: grain-oriented steel, three steps, core type with two wound limbs
[fraction, width] = steppedCore(3);
s.kCore  = 0.96*fraction*pi/4;  % net iron area / d^2 (stacking factor 0.96)
s.wCore  = width(1);            % widest step / d
s.rhoFe  = 7650;                % density                              [kg/m^3]
s.p15    = 0.89;                % loss at 1.5 T, 50 Hz                 [W/kg]
s.pExp   = 2.84;                % loss grows with this power of flux density
s.kBuild = 1.2;                 % extra loss of the finished core

% Copper windings: low voltage inside, half of each winding on each limb
s.rhoCu = 2.1e-8;               % resistivity at 75 deg C              [ohm m]
s.dCu   = 8960;                 % density                              [kg/m^3]
s.kEddy = 1.08;                 % extra loss by stray fields
s.fillL = 0.65;  s.fillH = 0.35;    % copper share of winding cross-section

% Clearances [m]
s.cCore = 5e-3;                 % core to low-voltage winding
s.cDuct = 12e-3;                % between the windings (oil duct and barrier)
s.cLimb = 14e-3;                % between the windings of the two limbs
s.cEnd  = 35e-3;                % winding to yoke, each end
s.cTank = 50e-3;                % winding to tank wall, each side
s.hOil  = 0.30;                 % extra tank height for oil and leads

% Limits
s.Bmax = 1.7;                   % flux density                         [T]
s.Jmax = 4e6;                   % current density                      [A/m^2]
s.Z    = [0.036 0.044];         % short-circuit impedance, 4 % +/- 10 %
s.rise = 45;                    % mean temperature rise of tank wall   [K]
s.hWall = 12.5;                 % cooling of a plain wall              [W/(m^2 K)]
s.hTube = 8.8;                  % cooling of added tubes               [W/(m^2 K)]

% Prices of finished material, labour included
s.cCu = 12;  s.cFe = 4;         % copper, core                         [USD/kg]
s.cTankArea = 40;               % tank wall and tubes                  [USD/m^2]

% Value of losses
s.energy = 0.10;                % price of energy                      [USD/kWh]
s.years = 20;  s.interest = 0.08;
s.peakLoad = 0.8;               % peak load / rating
s.lossFactor = 0.3;             % mean of (load/peak)^2 over the year
end
