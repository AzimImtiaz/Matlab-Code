function p = powerMeter(v, i, fs)
%POWERMETER  Sampling wattmeter: P (W), S (VA), pf, non-active power and energy (kWh).
arguments
    v (1,:) double
    i (1,:) double
    fs (1,1) double {mustBePositive}
end
if numel(v) ~= numel(i), error('powerMeter:length', 'Voltage and current need the same number of samples.'); end
p.P = mean(v.*i);  p.V = sqrt(mean(v.^2));  p.I = sqrt(mean(i.^2));
p.S = p.V*p.I;  p.pf = p.P/p.S;  p.N = sqrt(max(p.S^2 - p.P^2, 0));
p.energy = p.P*numel(v)/fs/3.6e6;
end
