function y = hilbertTransform(x)
%HILBERTTRANSFORM  Shift every frequency component by -90 degrees.
N = numel(x);
k = 0:N-1;
sgn = (k > 0 & k < N/2) - (k > N/2);
y = real(ifft(-1i*sgn.*fft(x)));
end
