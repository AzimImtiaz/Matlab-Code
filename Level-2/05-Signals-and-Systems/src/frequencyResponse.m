function H = frequencyResponse(num, den, f)
%FREQUENCYRESPONSE  H(s) on the imaginary axis, f in Hz.
s = 2i*pi*f;
H = polyval(num, s)./polyval(den, s);
end
