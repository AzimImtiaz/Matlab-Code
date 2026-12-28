function p = servoParameters()
%SERVOPARAMETERS  Small permanent-magnet DC servo motor (assumed typical values).
%   State equations:  L di/dt = v - R i - K w,   J dw/dt = K i - b w - TL,
%   dtheta/dt = w. SI units throughout.
p.R = 2.0;                  % armature resistance              [ohm]
p.L = 5e-3;                 % armature inductance              [H]
p.K = 0.05;                 % torque = back-EMF constant       [N m/A]
p.J = 2e-4;                 % motor and load inertia           [kg m^2]
p.b = 1e-4;                 % viscous friction                 [N m s/rad]
p.Vmax = 24;                % supply voltage limit             [V]
p.quantum = 2*pi/4096;      % encoder step, 1024 lines x 4     [rad]
end
