function P = deviceLoss(d, i, duty, f)
%DEVICELOSS  Conduction plus switching loss for a current i during DUTY.
P = duty*(d.V0*i + d.r*i.^2) + d.Esw*i.*f;
end
