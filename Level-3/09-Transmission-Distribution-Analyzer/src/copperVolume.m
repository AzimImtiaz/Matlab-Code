function t = copperVolume(pf)
%COPPERVOLUME  Conductor volume of supply systems, relative to two-wire DC.
%   Equal power, distance, loss and highest voltage to earth (peak value).
%   The volumes follow from current, loss and section, not from a table.
V = 1;  P = 1;  loss = 0.1;  rho = 1;  L = 1;     % any values: only ratios matter
%        name                              power for current I        outer wires  neutral section
s = {'DC, 2 wires, one earthed',           @(I) V*I,                      2, 0; ...
    'DC, 2 wires, midpoint earthed',       @(I) 2*V*I,                    2, 0; ...
    'DC, 3 wires',                         @(I) 2*V*I,                    2, 0.5; ...
    'AC, 1 phase, one earthed',            @(I) V/sqrt(2)*I*pf,           2, 0; ...
    'AC, 1 phase, midpoint earthed',       @(I) 2*V/sqrt(2)*I*pf,         2, 0; ...
    'AC, 3 phase, 3 wires',                @(I) 3*V/sqrt(2)*I*pf,         3, 0; ...
    'AC, 3 phase, 4 wires',                @(I) 3*V/sqrt(2)*I*pf,         3, 0.5};
vol = zeros(size(s, 1), 1);
for k = 1:size(s, 1)
    I = P/s{k,2}(1);  a = s{k,3}*I^2*rho*L/loss;  % balanced load: no neutral current
    vol(k) = (s{k,3} + s{k,4})*a*L;
end
t = table(s(:,1), vol/vol(1), 'VariableNames', {'system', 'volume'});
end
