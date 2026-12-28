function B = biotSavart(path, I, points)
%BIOTSAVART Magnetic field of a thin wire by numerical Biot-Savart summation.
%   PATH is M-by-3 (points along the wire, in the current direction) and
%   POINTS is N-by-3. The wire is cut into M-1 short straight pieces:
%       dB = mu0*I/(4*pi) * (dl x r_vec)/r^3
%   with r_vec measured from the middle of each piece. B is N-by-3 (T).
%   Accuracy needs pieces much shorter than the distance to the wire.
arguments
    path (:,3) double {mustBeFinite}
    I (1,1) double {mustBeFinite}
    points (:,3) double {mustBeFinite}
end
if size(path, 1) < 2
    error('EmField:shortPath', 'The wire path needs at least two points.');
end
mu0 = 4e-7*pi;
dl = diff(path);
mid = path(1:end-1,:) + dl/2;
B = zeros(size(points));
for n = 1:size(points, 1)
    r = points(n,:) - mid;
    r3 = sum(r.^2, 2).^1.5;
    if any(r3 == 0)
        B(n,:) = NaN;                    % the point lies on the wire
    else
        dB = cross(dl, r, 2) ./ r3;
        B(n,:) = mu0*I/(4*pi) * sum(dB, 1);
    end
end
end
