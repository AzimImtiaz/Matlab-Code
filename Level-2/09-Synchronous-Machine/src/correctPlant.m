function r = correctPlant(m, Pplant, pfPlant, pfTarget)
%CORRECTPLANT  Excite the loaded motor so that the whole plant reaches pfTarget.
Pm = m.Pshaft + m.Pmech;
Qplant = Pplant*tan(acos(pfPlant));
r.P = Pplant + Pm;
r.Qmotor = r.P*tan(acos(pfTarget)) - Qplant;    % negative: motor supplies it
r.E = excitationFor(m, Pm, r.Qmotor);
r.Iphase = hypot(Pm, r.Qmotor)/(3*m.V);
r.pfMotor = Pm/hypot(Pm, r.Qmotor);
line = @(P, Q) hypot(P, Q)/(sqrt(3)*m.V);       % delta: V is the line voltage
r.before = line(r.P, Qplant);                   % motor at unity power factor
r.after  = line(r.P, Qplant + r.Qmotor);
end
