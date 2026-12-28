function [T, raw] = measurementChain(true_, settings, seed)
%MEASUREMENTCHAIN  Virtual Pt100 instrument: sensor to displayed value.
%   Pt100 with lead wires -> current source -> amplifier with offset and gain
%   error -> noise and 50 Hz pick-up -> averaging -> ADC -> linearisation.
%   SETTINGS fields: wires (2 or 4), average (number of samples), bits,
%   pickup (V at the ADC). Returns the reading T in degC and the ADC codes.
arguments
    true_ (1,:) double
    settings (1,1) struct
    seed (1,1) double = 1
end
s = RandStream('mt19937ar', 'Seed', seed);
I = 1e-3;  gain = 12;  reference = 5;  lead = 0.4;  fs = 1000;
R = rtdSensor(true_) + 2*lead*(settings.wires == 2);
levels = (0:2^settings.bits - 1)*reference/2^settings.bits;
T = zeros(size(true_));  raw = zeros(settings.average, numel(true_));
for k = 1:numel(true_)
    n = (0:settings.average-1)/fs;
    v = gain*(1 + 4e-4)*(I*R(k) + 40e-6) + 1.5e-3*randn(s, size(n)) + settings.pickup*sin(2*pi*50*n + 2*pi*rand(s));
    raw(:,k) = adcConvert(min(max(v, 0), reference), 'sar', 'levels', levels);
    T(k) = rtdSensor(mean(raw(:,k))*reference/2^settings.bits/gain/I, 'inverse');
end
end
