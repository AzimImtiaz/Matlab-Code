function h = heartRate(r, fs)
%HEARTRATE  Mean rate (1/min) and interval variability SDNN, RMSSD (ms).
rr = diff(r)/fs;
h.rate = 60/mean(rr);  h.sdnn = 1e3*std(rr);  h.rmssd = 1e3*sqrt(mean(diff(rr).^2));
end
