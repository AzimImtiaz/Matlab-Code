function p = systemParameters()
%SYSTEMPARAMETERS  Carrier, message and sampling (SI units).
p.fc = 20e3;                    % carrier frequency               [Hz]
p.W  = 3400;                    % message bandwidth (telephone)   [Hz]
p.mu = 0.8;                     % modulation index
p.fs = 200e3;                   % sampling rate                   [Hz]
p.tones = [400 1100 2700];      % test message                    [Hz]
p.weights = [1 0.6 0.4];
end
