function [edges, names] = servoGraph(p, C)
%SERVOGRAPH  Signal flow graph of the position servo with the controller C(s).
%   Every branch is one physical relation; the electrical and mechanical lags
%   are the branches v -> i and torque -> speed.
names = {'reference', 'error', 'voltage', 'net voltage', 'current', 'speed', 'angle'};
unit = makeTf(1, 1);
list = {1, 2, unit
        2, 3, C
        3, 4, unit
        4, 5, makeTf(1, [p.L p.R])
        5, 6, makeTf(p.K, [p.J p.b])
        6, 4, makeTf(-p.K, 1)                   % back EMF
        6, 7, makeTf(1, [1 0])
        7, 2, makeTf(-1, 1)};                   % position feedback
edges = struct('from', list(:,1).', 'to', list(:,2).', 'G', list(:,3).');
end
