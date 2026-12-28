function [num, den] = butterworthSection(fc)
%BUTTERWORTHSECTION  Second-order low-pass filter, -3 dB at fc [Hz].
%   H(s) = wc^2/(s^2 + sqrt(2)*wc*s + wc^2)
wc = 2*pi*fc;
num = wc^2;
den = [1, sqrt(2)*wc, wc^2];
end
