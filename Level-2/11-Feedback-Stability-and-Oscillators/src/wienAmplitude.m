function a = wienAmplitude(w)
%WIENAMPLITUDE  Amplitude at the + input by the describing function.
%   For a sine wave the fundamental of the output must be exactly three times
%   the input. NaN if the gain is below three and no oscillation can start.
if (w.Rf1 + w.Rf2)/w.Rg <= 2, a = NaN; return, end
th = (0:255)*2*pi/256;
gain = @(a) 1 + w.Rf1/w.Rg + 2*mean(limiterVoltage(w, a*sin(th)/w.Rg).*sin(th))/a;
a = fzero(@(a) gain(a) - 3, [1e-3 1e4]);
end
