function type = dampingType(zeta)
%DAMPINGTYPE Classify a second-order response from its damping ratio.
%   A tolerance of 1e-6 is used because floating-point component values
%   almost never give a damping ratio of exactly 1.
if abs(zeta - 1) < 1e-6
    type = 'critically damped';
elseif zeta > 1
    type = 'overdamped';
elseif zeta == 0
    type = 'undamped';
else
    type = 'underdamped';
end
end
