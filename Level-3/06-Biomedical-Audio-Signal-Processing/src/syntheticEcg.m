function e = syntheticEcg(duration, fs, heartRate, ectopicFraction, seed)
%SYNTHETICECG  Artificial ECG in mV. NOT patient data.
%   Every beat is a sum of Gaussian waves (P, Q, R, S, T) and a raised ST
%   segment of 0.1 mV. The beat interval follows breathing and a random part.
%   Ectopic beats come early, are wide and have no P wave.
%   Fields: t, x, r (sample of every R wave), ectopic, st (true ST level).
arguments
    duration (1,1) double {mustBePositive}
    fs (1,1) double {mustBeGreaterThanOrEqual(fs, 100)}
    heartRate (1,1) double {mustBeInRange(heartRate, 30, 200)} = 70
    ectopicFraction (1,1) double {mustBeInRange(ectopicFraction, 0, 0.5)} = 0
    seed (1,1) double = 1
end
s = RandStream('mt19937ar', 'Seed', seed);
e.t = (0:round(duration*fs)-1)/fs;  e.x = zeros(size(e.t));  e.r = [];  e.ectopic = logical([]);
at = 0.5;  rr = 60/heartRate;  previous = false;
%        mV     position width (s)
normal = [0.12 -0.170 0.025; -0.12 -0.030 0.009; 1.10 0 0.011; -0.22 0.030 0.010; 0.30 0.270 0.045];
wide   = [1.40  0     0.032; -0.45  0.080 0.030; -0.35 0.300 0.060];
while at < duration - 0.5
    odd = ~previous && ~isempty(e.r) && rand(s) < ectopicFraction;
    if odd, at = at - 0.3*rr; end                % premature
    waves = normal;  if odd, waves = wide; end
    for w = waves.'
        e.x = e.x + w(1)*exp(-((e.t - at - w(2)).^2)/(2*w(3)^2));
    end
    if ~odd                                      % ST segment, joins the T wave
        e.x = e.x + 0.1./(1 + exp(-(e.t - at - 0.055)/0.004))./(1 + exp((e.t - at - 0.24)/0.02));
    end
    e.r(end+1) = round(at*fs) + 1;  e.ectopic(end+1) = odd;
    step = rr*(1 + 0.05*sin(2*pi*0.25*at) + 0.02*randn(s));
    if odd, step = 1.35*rr; end                  % compensatory pause
    at = at + step;  previous = odd;
end
e.fs = fs;  e.st = 0.1;
end
