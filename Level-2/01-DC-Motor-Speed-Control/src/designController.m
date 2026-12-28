function c = designController(p)
%DESIGNCONTROLLER  Cascaded PI current and speed loops.
%   Inner loop: the PI zero cancels the armature pole Ra/La and back EMF is
%   fed forward, so ia/iref = wci/(s + wci).
%   Outer loop: crossover a factor of 5 below the inner bandwidth and PI zero
%   a factor of 5 below crossover. Expected phase margin is about
%   90 - atan(1/5) - atan(1/5) = 67 degrees.
c.Vdc  = 300;                       % four-quadrant chopper DC link [V]
c.fsw  = 10e3;                      % assumed switching frequency   [Hz]
c.Imax = 2*p.Irated;                % armature current limit        [A]

c.wci = 2*pi*100;                   % current-loop bandwidth, fsw/100 [rad/s]
c.Kpi = c.wci*p.La;                 % [V/A]
c.Kii = c.wci*p.Ra;                 % [V/(A s)]

c.wcs = c.wci/5;                    % speed-loop crossover target   [rad/s]
c.Kpw = c.wcs*p.J/p.K;              % [A s/rad]
c.Kiw = c.Kpw*c.wcs/5;              % [A/rad]

% Set-point weight: the proportional path acts on b*wref - w.
% With zero ratio 1/5 the closed-loop poles solve s^2 + wcs*s + wcs^2/5 = 0.
% A plain PI (b = 1) has its zero at wcs/5, slower than both poles, which
% causes overshoot. This b moves the zero onto the slow pole and cancels it.
slowPole = c.wcs*(1 - sqrt(1 - 4/5))/2;
c.b = (c.Kiw/c.Kpw)/slowPole;       % 0.724

% Back-calculation anti-windup. In the speed loop, tracking with the integral
% time itself would let the integrator charge towards Imax while the current
% is limited, so the faster rate wcs is used.
c.Kai = c.Kii/c.Kpi;                % [1/s]
c.Kaw = c.wcs;                      % [1/s]
end
