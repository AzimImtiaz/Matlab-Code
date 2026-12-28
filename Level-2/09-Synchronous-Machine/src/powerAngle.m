function [P, Pexc, Prel] = powerAngle(xd, xq, V, E, delta)
%POWERANGLE  Power per unit: excitation part and reluctance part.
Pexc = E*V/xd*sin(delta);
Prel = V^2/2*(1/xq - 1/xd)*sin(2*delta);
P = Pexc + Prel;
end
