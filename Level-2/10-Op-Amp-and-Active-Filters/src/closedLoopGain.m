function H = closedLoopGain(a, G, f)
%CLOSEDLOOPGAIN  Non-inverting amplifier with ideal gain G and one-pole op-amp.
A = a.A0./(1 + 1i*f*a.A0/a.GBW);
H = A./(1 + A/G);
end
