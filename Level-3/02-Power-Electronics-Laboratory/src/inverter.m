function r = inverter(type, Vdc, m, mf, R, L, f)
%INVERTER  Output of an ideal voltage-source inverter with an R-L load.
%   'square'    single-phase bridge, 180 degree conduction
%   'bipolar'   single-phase PWM with the two levels +Vdc and -Vdc
%   'unipolar'  single-phase PWM with the levels +Vdc, 0 and -Vdc
%   'sixstep'   three-phase bridge, 180 degree conduction
%   'pwm3'      three-phase sinusoidal PWM
%   m: modulation index, mf: carrier/fundamental frequency ratio. The load is
%   R-L per phase; the three-phase load is star connected without neutral.
arguments
    type (1,:) char {mustBeMember(type, {'square', 'bipolar', 'unipolar', 'sixstep', 'pwm3'})}
    Vdc (1,1) double {mustBePositive}
    m (1,1) double {mustBeNonnegative} = 1
    mf (1,1) double {mustBeInteger, mustBePositive} = 21
    R (1,1) double {mustBePositive} = 10
    L (1,1) double {mustBeNonnegative} = 20e-3
    f (1,1) double {mustBePositive} = 50
end
n = 2^17;                                        % samples per fundamental period
x = ((0:n-1) + 0.5)/n;
carrier = 2/pi*asin(sin(2*pi*mf*x));              % triangle between -1 and 1
sine = @(shift) m*sin(2*pi*(x - shift));
leg = @(s) Vdc/2*(2*(s > 0) - 1);                % leg voltage to the DC midpoint
switch type
    case 'square',   v = 2*leg(sin(2*pi*x));
    case 'bipolar',  v = 2*leg(sine(0) - carrier);
    case 'unipolar', v = leg(sine(0) - carrier) - leg(-sine(0) - carrier);
    case 'sixstep',  legs = [leg(sin(2*pi*x)); leg(sin(2*pi*(x - 1/3))); leg(sin(2*pi*(x + 1/3)))];
    case 'pwm3',     legs = [leg(sine(0) - carrier); leg(sine(1/3) - carrier); leg(sine(-1/3) - carrier)];
end
if any(strcmp(type, {'sixstep', 'pwm3'}))
    v = legs(1,:) - mean(legs, 1);               % phase voltage of the star load
    r.vab = legs(1,:) - legs(2,:);
    r.Vab = harmonics(r.vab, 3);
    legsPerLoad = 3;
else
    legsPerLoad = 1;
end
r.t = x/f;  r.v = v;
r.i = steadyCurrent(v, R, L, 1/f/n);
r.V = harmonics(v, max(200, 4*mf));
r.I = harmonics(r.i, max(200, 4*mf));
r.thdV = totalDistortion(r.V);  r.thdI = totalDistortion(r.I);
r.P = legsPerLoad*R*mean(r.i.^2);
r.Pbridge = legsPerLoad*mean(v.*r.i);
r.switchings = nnz(diff(v) ~= 0);
end

function i = steadyCurrent(v, R, L, h)
% Exact R-L response to a stepwise constant voltage, periodic start value.
if L == 0, i = v/R;  return, end
a = exp(-h*R/L);
y = filter((1 - a)/R, [1 -a], v);                % response from zero current
i0 = y(end)/(1 - a^numel(v));                    % value that repeats after one period
i = y + i0*a.^(1:numel(v));
i = ([i0 i(1:end-1)] + i)/2;                     % value at the middle of each sample
end
