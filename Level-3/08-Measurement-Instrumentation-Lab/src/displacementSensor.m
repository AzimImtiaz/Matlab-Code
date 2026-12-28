function v = displacementSensor(x, kind)
%DISPLACEMENTSENSOR  Output in V for a position X in mm.
%   'lvdt'       +-10 mm, 0.5 V/mm, third-order error of 0.25 % at full scale
%   'ultrasonic' echo time in s for a distance in mm at 20 degC
%   'inductive'  proximity switch: 0/1 with 8 mm switch-on and 9 mm release
arguments
    x (1,:) double
    kind (1,:) char {mustBeMember(kind, {'lvdt', 'ultrasonic', 'inductive'})}
end
switch kind
    case 'lvdt',       v = 5*(x/10 - 0.0025*(x/10).^3);
    case 'ultrasonic', v = 2*x*1e-3/soundSpeed(20);
    case 'inductive'
        v = zeros(size(x));  on = 0;
        for k = 1:numel(x), if x(k) <= 8, on = 1; elseif x(k) >= 9, on = 0; end, v(k) = on; end
end
end
