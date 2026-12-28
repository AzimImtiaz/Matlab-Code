function r = simulateOpenLoop(p, segments, x0)
%SIMULATEOPENLOOP  Motor response to a sequence of constant-input segments.
%   segments is a struct array with fields
%       duration [s], V [V], Rext [ohm], Tload [N m], and
%       Iswitch  [A]  end the segment early when ia falls to this value
%                     (NaN = run for the full duration)
%   and optionally
%       stopSpeed [rad/s]  end the segment when the speed falls to this value
%   Integrating piecewise keeps the solver from stepping over a switching
%   instant.
if nargin < 3, x0 = [0; 0]; end
r = struct('t', [], 'ia', [], 'w', [], 'V', [], 'Rext', [], 'Tload', [], 'tSwitch', []);
t0 = 0;
x  = x0(:);
for k = 1:numel(segments)
    g = segments(k);
    opt = odeset('RelTol', 1e-8, 'AbsTol', 1e-8, 'MaxStep', 1e-3);
    if ~isnan(g.Iswitch)
        opt = odeset(opt, 'Events', @(t, x) fallsTo(x(1), g.Iswitch));
    elseif isfield(g, 'stopSpeed')
        opt = odeset(opt, 'Events', @(t, x) fallsTo(x(2), g.stopSpeed));
    end
    [t, y] = ode45(@(t, x) motorDerivatives(p, x, g.V, g.Rext, g.Tload), ...
                   t0 + [0 g.duration], x, opt);
    if ~isnan(g.Iswitch) && t(end) >= t0 + g.duration
        error('simulateOpenLoop:noSwitch', ...
              'Segment %d: current never fell to %.1f A.', k, g.Iswitch);
    end
    one = ones(size(t));
    r.t     = [r.t;     t];
    r.ia    = [r.ia;    y(:,1)];
    r.w     = [r.w;     y(:,2)];
    r.V     = [r.V;     g.V*one];
    r.Rext  = [r.Rext;  g.Rext*one];
    r.Tload = [r.Tload; g.Tload*one];
    t0 = t(end);
    x  = y(end,:).';
    r.tSwitch(end+1) = t0;
end
end

function [value, isTerminal, direction] = fallsTo(signal, level)
value = signal - level;
isTerminal = 1;
direction = -1;
end
