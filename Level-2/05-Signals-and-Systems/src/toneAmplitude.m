function A = toneAmplitude(x, t, f)
%TONEAMPLITUDE  Amplitudes of tones at the frequencies f, by least squares.
w = 2*pi*t(:)*f(:).';
c = [cos(w) sin(w)]\x(:);
n = numel(f);
A = reshape(hypot(c(1:n), c(n+1:end)), size(f));
end
