function m = meterValues(x)
%METERVALUES  What different meters show for one or more full periods X.
%   rms       true RMS instrument
%   average   rectifying instrument, calibrated for sine waves (factor 1.1107)
%   mean      moving coil instrument (DC value)
%   form, crest  form factor and crest factor
m.mean = mean(x);  m.rms = sqrt(mean(x.^2));  a = mean(abs(x));
m.average = pi/(2*sqrt(2))*a;  m.form = m.rms/a;  m.crest = max(abs(x))/m.rms;
m.error = 100*(m.average/m.rms - 1);
end
