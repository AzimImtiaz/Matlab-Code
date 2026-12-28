function m = converterModel(name, s)
%CONVERTERMODEL  Switched linear model  dx/dt = A{k} x + B{k} [Vin; Vd].
%   k = 1: switch on, k = 2: diode on, k = 3: both off (discontinuous mode).
%   Two-state converters: x = [iL; vC]. Cuk and SEPIC: x = [i1; i2; vC1; vC2].
%   iD x is the diode current while it conducts, iS x the switch current,
%   iIn{k} x the source current and vo x the output voltage. The output is
%   given as a positive number for the inverting converters too.
L = s.L;  C = s.C;  R = s.R;  r = s.rL;  q = s.Ron;  d = s.rd;
load_ = -1/(R*C);
off = {[0 0; 0 load_], [0 0; 0 0]};              % inductor empty, capacitor feeds load
switch name
    case 'buck'
        m.A = {[-(r+q)/L -1/L; 1/C load_], [-(r+d)/L -1/L; 1/C load_], off{1}};
        m.B = {[1/L 0; 0 0], [0 -1/L; 0 0], off{2}};
        m.iIn = {[1 0], [0 0], [0 0]};
        m.gain = @(D) D;
    case 'boost'
        m.A = {[-(r+q)/L 0; 0 load_], [-(r+d)/L -1/L; 1/C load_], off{1}};
        m.B = {[1/L 0; 0 0], [1/L -1/L; 0 0], off{2}};
        m.iIn = {[1 0], [1 0], [0 0]};
        m.gain = @(D) 1./(1 - D);
    case 'buck-boost'
        m.A = {[-(r+q)/L 0; 0 load_], [-(r+d)/L -1/L; 1/C load_], off{1}};
        m.B = {[1/L 0; 0 0], [0 -1/L; 0 0], off{2}};
        m.iIn = {[1 0], [0 0], [0 0]};
        m.gain = @(D) D./(1 - D);
    case 'cuk'      % on: C1 discharges through the switch into L2 and the load
        a = s.L2;  c = s.C1;
        m.A = {[-(r+q)/L -q/L 0 0; -q/a -(r+q)/a 1/a -1/a; 0 -1/c 0 0; 0 1/C 0 load_]
               [-(r+d)/L -d/L -1/L 0; -d/a -(r+d)/a 0 -1/a; 1/c 0 0 0; 0 1/C 0 load_]};
        m.B = {[1/L 0; 0 0; 0 0; 0 0], [1/L -1/L; 0 -1/a; 0 0; 0 0]};
        m.iIn = {[1 0 0 0], [1 0 0 0]};
        m.gain = @(D) D./(1 - D);
    case 'sepic'    % i2 flows upwards through L2, towards the diode
        a = s.L2;  c = s.C1;
        m.A = {[-(r+q)/L -q/L 0 0; -q/a -(r+q)/a 1/a 0; 0 -1/c 0 0; 0 0 0 load_]
               [-(r+d)/L -d/L -1/L -1/L; -d/a -(r+d)/a 0 -1/a; 1/c 0 0 0; 1/C 1/C 0 load_]};
        m.B = {[1/L 0; 0 0; 0 0; 0 0], [1/L -1/L; 0 -1/a; 0 0; 0 0]};
        m.iIn = {[1 0 0 0], [1 0 0 0]};
        m.gain = @(D) D./(1 - D);
    otherwise
        error('converterModel:name', 'Unknown converter "%s".', name);
end
m.name = name;  m.spec = s;
n = size(m.A{1}, 1);
m.iD = [ones(1, n/2) zeros(1, n/2)];             % sum of the inductor currents
m.iS = m.iD;
m.vo = [zeros(1, n-1) 1];
end
