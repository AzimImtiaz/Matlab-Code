function r = simulateTap(V, options)
%SIMULATETAP  On-load tap changer of a substation transformer.
%   V is the secondary voltage without tap action (p.u., one value per
%   minute). The tap moves one step if the voltage stays outside the dead band
%   for DELAY minutes.
arguments
    V (1,:) double {mustBePositive}
    options.target (1,1) double = 1
    options.band (1,1) double {mustBePositive} = 0.0125
    options.step (1,1) double {mustBePositive} = 0.0125
    options.range (1,1) double {mustBeInteger, mustBePositive} = 8
    options.delay (1,1) double {mustBeInteger, mustBePositive} = 2
end
if options.band < options.step/2, error('simulateTap:hunting', 'The dead band must be at least half a step, or the tap never rests.'); end
n = 0;  wait_ = 0;  r.tap = zeros(size(V));  r.V = r.tap;
for k = 1:numel(V)
    v = V(k)*(1 + n*options.step);  e = v - options.target;
    if abs(e) > options.band, wait_ = wait_ + 1; else, wait_ = 0; end
    if wait_ >= options.delay && abs(n - sign(e)) <= options.range, n = n - sign(e);  wait_ = 0;  v = V(k)*(1 + n*options.step); end
    r.tap(k) = n;  r.V(k) = v;
end
r.operations = nnz(diff([0 r.tap]));
end
