function r = startingMethods(m)
%STARTINGMETHODS  Line current and torque at standstill, as ratios to full load.
full = solveMotor(m, m.sFull);
I0 = abs(full.I1);  T0 = full.T;
s = solveMotor(m, 1);
Rbest = m.R2/maximumTorque(m).s - m.R2;         % pull-out moved to standstill
w = solveMotor(m, 1, m.V, m.f, Rbest);
tap = 0.65;
r.name = {'Direct on line'; 'Star-delta (delta-rated motor)'; 'Autotransformer, 65 % tap'
          'Rotor resistance (wound rotor)'};
r.current = [abs(s.I1)*[1; 1/3; tap^2]; abs(w.I1)]/I0;
r.torque  = [s.T*[1; 1/3; tap^2]; w.T]/T0;
r.Rext = Rbest;
end
