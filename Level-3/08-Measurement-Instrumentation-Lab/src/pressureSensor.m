function v = pressureSensor(p, options)
%PRESSURESENSOR  Bridge sensor 0-10 bar, 20 mV full scale, with real errors.
%   P is a sequence of pressures in bar, because hysteresis depends on the
%   history. V in mV contains offset, gain error, curvature, hysteresis and
%   repeatability noise (all in percent of full scale).
arguments
    p (1,:) double {mustBeNonnegative}
    options.offset (1,1) double = 0.8
    options.gain (1,1) double = 1.5
    options.curvature (1,1) double = 0.6
    options.hysteresis (1,1) double = 0.4
    options.noise (1,1) double = 0.05
    options.seed (1,1) double = 1
end
s = RandStream('mt19937ar', 'Seed', options.seed);
x = p/10;  w = options.hysteresis/100;
m = zeros(size(x));  z = 0;                       % play operator: the element follows with a dead band
for k = 1:numel(x), z = min(max(z, x(k) - w/2), x(k) + w/2);  m(k) = z; end
y = m + options.offset/100 + options.gain/100*m + 4*options.curvature/100*m.*(1 - m) + options.noise/100*randn(s, size(x));
v = 20*y;
end
