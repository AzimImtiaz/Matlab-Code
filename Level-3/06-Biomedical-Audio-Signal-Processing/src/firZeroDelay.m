function [y, h] = firZeroDelay(x, edges, fs, order, kind)
%FIRZERODELAY  Linear-phase FIR filter (Hamming window) with its delay removed.
%   KIND: 'low', 'high' or 'stop'. ORDER must be even.
arguments
    x (1,:) double
    edges (1,:) double {mustBePositive}
    fs (1,1) double {mustBePositive}
    order (1,1) double {mustBeInteger, mustBePositive}
    kind (1,:) char {mustBeMember(kind, {'low', 'high', 'stop'})}
end
if mod(order, 2) || any(edges >= fs/2), error('firZeroDelay:design', 'Even order and edges below fs/2 are required.'); end
n = -order/2:order/2;
low = @(f) lowpass_(2*f/fs, n);
switch kind
    case 'low',  h = low(edges);
    case 'high', h = -low(edges);                h(order/2+1) = h(order/2+1) + 1;
    case 'stop', h = low(edges(1)) - low(edges(2));  h(order/2+1) = h(order/2+1) + 1;
end
h = h.*(0.54 + 0.46*cos(2*pi*n/order));
if strcmp(kind, 'high'), h = h - sum(h)/numel(h); else, h = h/sum(h); end     % exact gain at 0 Hz
pad = min(order/2, numel(x) - 1);
v = [2*x(1) - x(pad+1:-1:2), x, 2*x(end) - x(end-1:-1:end-pad)];
v = conv(v, h);
y = v(order/2 + pad + (1:numel(x)));
end

function h = lowpass_(w, n), h = sin(pi*w*n)./(pi*n);  h(n == 0) = w; end
