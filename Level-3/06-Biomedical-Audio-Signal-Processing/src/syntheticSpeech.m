function x = syntheticSpeech(duration, fs, seed)
%SYNTHETICSPEECH  Artificial speech-like sound, not a recording of a person.
%   Glottal pulses with moving pitch pass three formant resonators; syllables
%   alternate with noise bursts and pauses.
arguments
    duration (1,1) double {mustBePositive}
    fs (1,1) double {mustBeGreaterThanOrEqual(fs, 8000)}
    seed (1,1) double = 1
end
s = RandStream('mt19937ar', 'Seed', seed);
vowels = [730 1090 2440; 270 2290 3010; 300 870 2240; 530 1840 2480; 570 840 2410];  % Hz, a i u e o
x = zeros(1, round(duration*fs));  at = 1;
while at < numel(x)
    n = round(fs*(0.14 + 0.12*rand(s)));  t = (0:n-1)/fs;
    pitch = 110 + 30*rand(s) - 40*t;
    phase = cumsum(pitch)/fs;  v = double(diff([0 floor(phase)]) > 0);         % pulse train
    for F = vowels(randi(s, 5), :)
        r = exp(-pi*90/fs);  a = [1, -2*r*cos(2*pi*F/fs), r^2];
        v = applySections([sum(a) 0 0 a], v);
    end
    v = v/max(abs(v)).*sin(pi*(0:n-1)/n).^0.5;
    m = round(0.05*fs);  h = 0.12*randn(s, 1, m).*sin(pi*(0:m-1)/m);           % consonant
    h = h - [0 h(1:end-1)];
    piece = [h, v, zeros(1, round(fs*(0.03 + 0.15*(rand(s) < 0.3))))];
    k = at:min(at + numel(piece) - 1, numel(x));
    x(k) = piece(1:numel(k));  at = at + numel(piece);
end
x = 0.8*x/max(abs(x));
end
