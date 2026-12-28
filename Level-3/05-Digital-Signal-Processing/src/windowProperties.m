function p = windowProperties(w)
%WINDOWPROPERTIES  Main-lobe width, highest side lobe and noise bandwidth.
%   Widths are in bins of a DFT with the same length as the window.
N = numel(w);  Z = 512*N;
W = abs(fft(w, Z));  W = W(1:Z/2)/W(1);
zero = find(diff(W) > 0, 1);                     % first minimum
p.mainLobe = 2*(zero - 1)/512;                   % between the first zeros
half = find(W < sqrt(0.5), 1);
p.halfPower = 2*interp1(W(half-1:half), [half-2 half-1], sqrt(0.5))/512;
p.sideLobe = 20*log10(max(W(zero:end)));
p.noiseBandwidth = N*sum(w.^2)/sum(w)^2;
end
