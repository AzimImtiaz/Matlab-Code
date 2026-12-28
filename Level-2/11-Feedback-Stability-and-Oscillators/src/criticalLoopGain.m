function T0 = criticalLoopGain(fp)
%CRITICALLOOPGAIN  Largest stable DC loop gain with three poles (Routh).
T0 = sum(fp)*sum(1./fp) - 1;
end
