function G = plantModel(name, p)
%PLANTMODEL  Transfer functions derived from the circuit and motion equations.
%   'rlc'       capacitor voltage / source voltage:  1/(LC s^2 + RC s + 1)
%   'mass'      displacement / force:                1/(m s^2 + c s + k)
%   'speed'     motor speed / voltage:     K/((Js + b)(Ls + R) + K^2)
%   'position'  motor angle / voltage:     speed / s
%   P holds the parameters named in the formula.
switch name
    case 'rlc',      G = makeTf(1, [p.L*p.C, p.R*p.C, 1]);
    case 'mass',     G = makeTf(1, [p.m, p.c, p.k]);
    case 'speed',    G = makeTf(p.K, conv([p.J p.b], [p.L p.R]) + [0 0 p.K^2]);
    case 'position', G = connectTf('series', plantModel('speed', p), makeTf(1, [1 0]));
    otherwise, error('plantModel:name', 'Unknown plant "%s".', name);
end
end
