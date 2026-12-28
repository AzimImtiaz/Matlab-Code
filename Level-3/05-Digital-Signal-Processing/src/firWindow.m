function h = firWindow(order, edges, fs, window, type)
%FIRWINDOW  Linear-phase FIR filter by the window method.
%   EDGES is the cutoff frequency (or two of them) in Hz. TYPE is 'low',
%   'high', 'band' or 'stop'. WINDOW has ORDER + 1 points. The gain is not
%   rescaled, unlike in fir1.
arguments
    order (1,1) double {mustBeInteger, mustBePositive}
    edges (1,:) double {mustBePositive}
    fs (1,1) double {mustBePositive}
    window (1,:) double
    type (1,:) char {mustBeMember(type, {'low', 'high', 'band', 'stop'})} = 'low'
end
if any(edges >= fs/2), error('firWindow:edge', 'Cutoff frequencies must lie below fs/2.'); end
if numel(edges) ~= 1 + any(strcmp(type, {'band', 'stop'})), error('firWindow:edge', 'Wrong number of cutoff frequencies.'); end
if numel(window) ~= order + 1, error('firWindow:window', 'The window needs ORDER + 1 points.'); end
if any(strcmp(type, {'high', 'stop'})) && mod(order, 2)
    error('firWindow:order', 'High-pass and band-stop filters need an even order.');
end
n = (0:order) - order/2;
low = @(f) lowpass_(2*f/fs, n);  delta = double(n == 0);
switch type
    case 'low',  h = low(edges);
    case 'high', h = delta - low(edges);
    case 'band', h = low(edges(2)) - low(edges(1));
    case 'stop', h = delta - low(edges(2)) + low(edges(1));
end
h = h.*window;
end

function h = lowpass_(wc, n)                     % ideal low-pass, wc = 1 at fs/2
h = sin(pi*wc*n)./(pi*n);  h(n == 0) = wc;
end
