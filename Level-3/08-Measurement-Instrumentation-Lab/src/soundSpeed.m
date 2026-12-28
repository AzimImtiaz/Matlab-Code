function c = soundSpeed(T)
%SOUNDSPEED  Speed of sound in dry air in m/s for T in degC.
c = 331.3*sqrt(1 + T/273.15);
end
