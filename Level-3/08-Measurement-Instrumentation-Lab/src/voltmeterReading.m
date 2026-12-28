function [reading, true_] = voltmeterReading(V, R1, R2, Rm)
%VOLTMETERREADING  Voltage at R2 of a divider, measured with input resistance RM.
true_ = V*R2/(R1 + R2);
p = R2*Rm./(R2 + Rm);  reading = V*p./(R1 + p);
end
