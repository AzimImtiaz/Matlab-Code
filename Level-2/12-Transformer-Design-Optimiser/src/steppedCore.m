function [fraction, width, height] = steppedCore(n)
%STEPPEDCORE  Best core section with n steps inside a circle of diameter 1.
%   fraction  core area / circle area
%   width, height  size of the rectangles, widest first
%   Each corner lies on the circle at an angle. The area is stationary with
%   respect to every angle; the angles are improved one after another.
q = [0, (1:n)*pi/2/(n + 1), pi/2];              % corners, plus both ends
for sweep = 1:500
    old = q;
    for i = 2:n+1
        slope = @(x) cos(2*x) + sin(x)*sin(q(i-1)) - cos(q(i+1))*cos(x);
        q(i) = fzero(slope, [q(i-1), q(i+1)]);
    end
    if max(abs(q - old)) < 1e-12, break, end
end
width = cos(q(2:n+1));
height = sin(q(2:n+1));
fraction = sum(width.*diff([0 height]))/(pi/4);
end
