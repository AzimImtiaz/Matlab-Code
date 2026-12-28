function s = filterSpec()
%FILTERSPEC  Anti-aliasing filter for a speech channel sampled at 13.4 kHz.
%   Signals above 10 kHz would fold back into the 0 to 3.4 kHz band.
s.fp = 3400;            % passband edge                         [Hz]
s.fs = 10000;           % stopband edge                         [Hz]
s.As = 40;              % attenuation at and above fs           [dB]
s.Ap = 0.5;             % design ripple                         [dB]
s.limit = 1;            % allowed deviation of a finished unit  [dB]
s.C2 = 1e-9;            % smallest capacitor                    [F]
end
