function b = simulateBraking(p, c, method, w0, wStop)
%SIMULATEBRAKING  Stop the unloaded motor from speed w0 [rad/s].
%   method   'dynamic'       supply removed, armature closed on a resistor
%            'plugging'      supply reversed through a resistor, disconnected
%                            at wStop so the motor does not run backwards
%            'regenerative'  the closed-loop drive is given a zero reference
%   Every method is limited to the same peak current, c.Imax.
%   b has the time response (t from the start of braking, ia, w), the stopping
%   time, the external resistor Rext [ohm] and these energies [J]:
%       Esupply   net energy taken from the supply (negative = returned)
%       Eresistor heat in the external resistor
Ea = p.K*w0;                                    % back EMF when braking starts
i0 = (p.Tf + p.B*w0)/p.K;                       % no-load running current
seg = struct('duration', 5, 'V', 0, 'Rext', 0, 'Tload', 0, 'Iswitch', NaN, ...
             'stopSpeed', wStop);
switch method
    case 'dynamic'
        seg.Rext = Ea/c.Imax - p.Ra;
        r = simulateOpenLoop(p, seg, [i0; w0]);
    case 'plugging'
        seg.V = -p.Vrated;
        seg.Rext = (p.Vrated + Ea)/c.Imax - p.Ra;   % supply and EMF now add
        r = simulateOpenLoop(p, seg, [i0; w0]);
    case 'regenerative'
        tBrake = 0.5;                           % time to settle at w0 first
        s = struct('tRef1', 0.01, 'wRef1', w0, 'tRef2', tBrake, 'wRef2', 0, ...
                   'tLoad', 1.2, 'Tload', 0, 'tEnd', 1.2);
        r = simulateClosedLoop(p, c, s);
        first = find(r.t <= tBrake, 1, 'last');
        last  = find(r.t > tBrake & r.w <= wStop, 1);
        assert(~isempty(last), 'simulateBraking:noStop', 'The motor did not stop.');
        for f = {'t', 'ia', 'w', 'V'}
            r.(f{1}) = r.(f{1})(first:last);
        end
        r.t = r.t - tBrake;
    otherwise
        error('simulateBraking:method', 'Unknown braking method "%s".', method);
end
b.t = r.t;  b.ia = r.ia;  b.w = r.w;
b.Rext = seg.Rext;
b.time = r.t(end);
b.Esupply   = trapz(r.t, r.V.*r.ia);
b.Eresistor = trapz(r.t, seg.Rext*r.ia.^2);
end
