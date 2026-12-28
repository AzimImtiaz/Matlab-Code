function y = zeroPhase(sos, x, pad)
%ZEROPHASE  Filter forwards and backwards: no phase shift, squared magnitude.
%   The signal is extended by PAD samples at both ends (point reflection), so
%   that the filters settle outside the record. Only for recorded signals.
arguments
    sos (:,6) double
    x (1,:) double
    pad (1,1) double {mustBeInteger, mustBeNonnegative} = min(numel(x) - 1, 1000)
end
pad = min(pad, numel(x) - 1);
v = [2*x(1) - x(pad+1:-1:2), x, 2*x(end) - x(end-1:-1:end-pad)];
v = applySections(sos, v);
v = fliplr(applySections(sos, fliplr(v)));
y = v(pad + (1:numel(x)));
end
