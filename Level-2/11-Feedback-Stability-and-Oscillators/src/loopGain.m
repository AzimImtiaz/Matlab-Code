function T = loopGain(L, f)
%LOOPGAIN  Loop gain at frequency f [Hz].
%   L.T0 value at zero frequency, L.fp poles [Hz], L.fz zeros [Hz].
%   A negative zero frequency means a zero in the right half plane.
s = 1i*f(:);
T = reshape(L.T0*prod(1 + s./L.fz, 2)./prod(1 + s./L.fp, 2), size(f));
end
