function s = speedScenario(p)
%SPEEDSCENARIO  Reference and load steps used for every closed-loop run.
rpm = 2*pi/60;
s.tRef1 = 0.05;  s.wRef1 = 1000*rpm;        % start to 1000 rpm
s.tRef2 = 0.45;  s.wRef2 = 1750*rpm;        % step up to rated speed
s.tLoad = 0.80;  s.Tload = p.Trated;        % apply rated load torque
s.tEnd  = 1.20;
end
