function r = rectifier(phases, control, alpha, V, R, L, E, f)
%RECTIFIER  Bridge rectifier with ideal devices and an R-L-E load.
%   PHASES  1 or 3;  CONTROL 'full' (all thyristors) or 'half' (upper
%   thyristors, lower diodes). ALPHA is the firing angle [deg]; 'full' with
%   ALPHA = 0 is a diode bridge. V is the RMS line voltage, or the supply
%   voltage for one phase.
%   A single-phase bridge is treated as two phases of +v/2 and -v/2. The
%   upper group then switches to the next phase alpha after natural
%   commutation, and the lower group does the same (or follows the lowest
%   phase if it consists of diodes). Gate pulses last until the next firing.
arguments
    phases (1,1) double {mustBeMember(phases, [1 3])}
    control (1,:) char {mustBeMember(control, {'full', 'half'})}
    alpha (1,1) double {mustBeInRange(alpha, 0, 180)}
    V (1,1) double {mustBePositive}
    R (1,1) double {mustBePositive}
    L (1,1) double {mustBeNonnegative}
    E (1,1) double {mustBeNonnegative} = 0
    f (1,1) double {mustBePositive} = 50
end
n = 7200;                                        % steps per period (0.05 degree)
th = (0:n-1)*360/n + 180/n;                      % midpoints of the steps
if phases == 1
    m = 2;  v = sqrt(2)*V/2*[sind(th); -sind(th)];  first = 0;
else
    m = 3;  v = sqrt(2/3)*V*sind(th - [0; 120; 240]);  first = 30;
end
turn = 360/m;
upper = 1 + mod(floor((th - first - alpha)/turn), m);     % conducting upper device
if strcmp(control, 'full')
    lower = 1 + mod(floor((th - first - 180 - alpha)/turn), m);
else
    [~, lower] = min(v);
end
col = 1:n;
vOpen = v(sub2ind([m n], upper, col)) - v(sub2ind([m n], lower, col));

% Load current: exact exponential step while conducting; blocks at i = 0
h = 1/f/n;
if L > 0, a = exp(-h*R/L); else, a = 0; end
i = zeros(1, n);  conducting = false(1, n);
last = 0;
for pass = 1:400                                 % repeat periods until periodic
    begin = last;
    for k = 1:n
        x = a*last + (1 - a)*(vOpen(k) - E)/R;
        if last <= 0 && vOpen(k) <= E, x = 0; end
        x = max(x, 0);
        conducting(k) = x > 0;
        i(k) = x;  last = x;
    end
    if abs(last - begin) < 1e-9*max(max(i), 1e-9), break, end
end
vo = vOpen;  vo(~conducting) = E;                % open bridge: load shows its own EMF
is = i.*((upper == 1) - (lower == 1));           % current of the first supply line
r = struct('th', th, 'vo', vo, 'io', i, 'is', is, 'Vo', mean(vo), 'Io', mean(i));
r.continuous = all(conducting);
if phases == 1, r.vs = v(1,:) - v(2,:); else, r.vs = v(1,:); end
if phases == 1, vRms = V; else, vRms = V/sqrt(3); end
h1 = harmonics(is, 40);
r.Isrms = sqrt(mean(is.^2));
r.thd = totalDistortion(h1);
r.P = mean(sum(currents(i, upper, lower, m).*v, 1));
r.pf = r.P/((1 + 2*(phases == 3))*vRms*r.Isrms);
shift = angle(h1(1)) - angle(harmonics(r.vs, 1));
r.displacement = cos(shift);
r.Pload = mean(vo.*i);
end

function I = currents(i, upper, lower, m)
I = zeros(m, numel(i));
for k = 1:m, I(k, :) = i.*((upper == k) - (lower == k)); end
end
