function RC = largestTimeConstant(fm, mu)
%LARGESTTIMECONSTANT  Limit for a diode detector without diagonal clipping.
%   For a tone fm the capacitor can follow the steepest fall of the envelope
%   only if RC <= sqrt(1 - mu^2)/(2*pi*fm*mu).
RC = sqrt(1 - mu^2)./(2*pi*fm*mu);
end
