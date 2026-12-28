function m = testMessage(p, t)
%TESTMESSAGE  Sum of tones scaled so that its largest magnitude is 1.
m = p.weights*sin(2*pi*p.tones.'*t);
m = m/max(abs(m));
end
