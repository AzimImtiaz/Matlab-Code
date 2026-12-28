function t = standardTests(m, fLocked)
%STANDARDTESTS  Readings that the three standard tests would give.
%   DC test:       stator resistance
%   No-load test:  rated voltage; the slip just covers friction
%   Locked rotor:  rated current at reduced frequency fLocked
t.R1 = m.R1;
s0 = fzero(@(s) solveMotor(m, s).Pout, [1e-6, 0.02]);
n = solveMotor(m, s0);
t.noLoad = struct('V', m.V, 'I', abs(n.I1), 'P', n.Pin, 'slip', s0);
Irated = abs(solveMotor(m, m.sFull).I1);
unit = solveMotor(m, 1, 1, fLocked);
V = Irated/abs(unit.I1);
b = solveMotor(m, 1, V, fLocked);
t.locked = struct('V', V, 'I', Irated, 'P', b.Pin, 'f', fLocked);
end
