function P = friis(Pt, Gt, Gr, f, R, loss)
%FRIIS  Received power in W for a free-space link in the far field.
%   Gains as numbers (not dB), F in Hz, R in m, LOSS polarisation and
%   mismatch factor 0...1.
arguments
    Pt (1,1) double {mustBePositive}
    Gt (1,1) double {mustBePositive}
    Gr (1,1) double {mustBePositive}
    f double {mustBePositive}
    R double {mustBePositive}
    loss (1,1) double {mustBeInRange(loss, 0, 1)} = 1
end
P = Pt*Gt*Gr*loss*(299792458./(4*pi*f.*R)).^2;
end
