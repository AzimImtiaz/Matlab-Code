function s = sagTension(span, w, H, rise)
%SAGTENSION  Catenary between two supports.
%   SPAN in m, load W in N/m, horizontal tension H in N, RISE = height of the
%   right support above the left one. s.sag is the largest distance below the
%   chord, s.parabola the approximation, s.length the conductor length,
%   s.tension the higher support tension, s.lowest the lowest point from the left.
arguments
    span (1,1) double {mustBePositive}
    w (1,1) double {mustBePositive}
    H (1,1) double {mustBePositive}
    rise (1,1) double = 0
end
a = H/w;                                          % catenary constant
x1 = -span/2 + a*asinh(rise/(2*a*sinh(span/(2*a))));  x2 = x1 + span;         % measured from the lowest point
y = @(x) a*(cosh(x/a) - 1);  s.y = @(x) y(x1 + x) - y(x1);
xs = a*asinh(rise/span);                          % slope equals the chord
s.sag = y(x1) + rise/span*(xs - x1) - y(xs);
s.parabola = w*span^2/(8*H);
s.length = a*(sinh(x2/a) - sinh(x1/a));  s.tension = H*cosh(max(abs([x1 x2]))/a);  s.lowest = -x1;
end
