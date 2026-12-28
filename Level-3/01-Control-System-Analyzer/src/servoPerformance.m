function q = servoPerformance(p, c, s)
%SERVOPERFORMANCE  Simulate one scenario and measure step and load response.
r = simulateServo(p, c, s);
before = r.t < s.tLoad;  after = ~before;
q = stepMetrics(r.t(before), r.theta(before), r.ref(1));
e = r.ref - r.theta;
q.iaeStep = trapz(r.t(before), abs(e(before)));                 % [rad s]
q.iaeLoad = trapz(r.t(after), abs(e(after)));
q.itae = trapz(r.t(before), r.t(before).*abs(e(before))) ...
       + trapz(r.t(after), (r.t(after) - s.tLoad).*abs(e(after)));
q.dip = max(abs(e(after)));                                     % largest load error [rad]
q.uRms = sqrt(mean(r.u.^2));
q.ripple = std(diff(r.u(r.t > s.tEnd - 0.1)));                  % voltage chatter at the end
q.run = r;
end
