function sos = notchSection(f0, Q, fs)
%NOTCHSECTION  Second-order notch: zeros on the unit circle at F0.
%   The -3 dB bandwidth is F0/Q.
arguments
    f0 (1,1) double {mustBePositive}
    Q (1,1) double {mustBePositive}
    fs (1,1) double {mustBePositive}
end
if f0 >= fs/2, error('notchSection:frequency', 'The notch must lie below fs/2.'); end
w = 2*pi*f0/fs;  g = 1/(1 + tan(w/(2*Q)));
sos = [g, -2*g*cos(w), g, 1, -2*g*cos(w), 2*g - 1];
end
