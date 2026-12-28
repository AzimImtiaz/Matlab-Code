function C = pidTransfer(c)
%PIDTRANSFER  C(s) = Kp + Ki/s + Kd s/(Tf s + 1).
C = makeTf([c.Kp*c.Tf + c.Kd, c.Kp + c.Ki*c.Tf, c.Ki], [c.Tf 1 0]);
if c.Ki == 0, C = makeTf([c.Kp*c.Tf + c.Kd, c.Kp], [c.Tf 1]); end
end
