function [code, steps] = adcConvert(v, kind, options)
%ADCCONVERT  Unipolar ADC 0...REFERENCE.
%   'sar'        successive approximation; LEVELS holds the 2^N DAC levels
%   'dual'       dual-slope integration; the mean over the first phase counts
%   For 'dual', V is a function handle and the conversion starts at t = 0.
%   STEPS lists the DAC voltages tried ('sar', scalar V) or the clock count.
arguments
    v
    kind (1,:) char {mustBeMember(kind, {'sar', 'dual'})}
    options.levels (1,:) double = dacLevels(8, 5)
    options.reference (1,1) double {mustBePositive} = 5
    options.counts (1,1) double {mustBeInteger, mustBePositive} = 20000
    options.time (1,1) double {mustBePositive} = 0.02
end
if strcmp(kind, 'sar')
    n = log2(numel(options.levels));
    if n ~= round(n), error('adcConvert:levels', 'The number of levels must be a power of two.'); end
    half = (options.levels(2) - options.levels(1))/2;                         % shift: rounding, not cutting
    code = zeros(size(v));  steps = zeros(1, n);
    for k = n-1:-1:0
        trial = code + 2^k;  d = reshape(options.levels(trial + 1), size(v)) - half;
        steps(n - k) = d(1);  code(v >= d) = trial(v >= d);
    end
else
    t = ((0:options.counts-1) + 0.5)*options.time/options.counts;
    charge = mean(v(t));                          % up-slope: fixed time, unknown input
    code = min(max(round(options.counts*charge/options.reference), 0), options.counts);  steps = code;
end
end
