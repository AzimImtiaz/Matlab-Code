function w = conductorLoad(c, ice, wind)
%CONDUCTORLOAD  Resulting load per metre in N/m for ice (m) and wind (Pa).
%   w.vertical, w.horizontal, w.total and the swing angle w.angle in degrees.
w.vertical = 9.80665*(c.mass + 913*pi*((c.radius + ice)^2 - c.radius^2));
w.horizontal = wind*2*(c.radius + ice);
w.total = hypot(w.vertical, w.horizontal);  w.angle = atan2d(w.horizontal, w.vertical);
end
