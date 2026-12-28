function L = followerLoop(o, CL, Riso)
%FOLLOWERLOOP  Loop gain of a voltage follower with a capacitive load.
%   o.A0, o.GBW [Hz], o.Ro [ohm]; CL load [F]; Riso resistor outside the loop.
L.T0 = o.A0;
L.fp = [o.GBW/o.A0, 1/(2*pi*(o.Ro + Riso)*CL)];
L.fz = zeros(1, 0);
if Riso > 0, L.fz = 1/(2*pi*Riso*CL); end
end
