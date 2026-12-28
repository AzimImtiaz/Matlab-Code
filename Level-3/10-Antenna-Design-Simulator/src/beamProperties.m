function b = beamProperties(theta, U)
%BEAMPROPERTIES  Main lobe and side lobes of a cut U(theta), theta in rad.
%   b.direction, b.hpbw (half power), b.fnbw (first nulls), all in degrees, and
%   b.sll, the highest side lobe in dB. NaN if a value does not exist in the cut.
arguments
    theta (1,:) double
    U (1,:) double {mustBeNonnegative}
end
[top, k] = max(U);  b.direction = rad2deg(theta(k));  n = numel(U);
l = find(U(1:k) < top/2, 1, 'last');  r = k - 1 + find(U(k:end) < top/2, 1);
cross = @(i, j) interp1(U([i j]), theta([i j]), top/2);
b.hpbw = NaN;  b.fnbw = NaN;  b.sll = NaN;
if ~isempty(l) && ~isempty(r), b.hpbw = rad2deg(cross(r-1, r) - cross(l, l+1)); end
dip = find(diff(sign(diff(U))) > 0) + 1;          % minima
i = max(dip(dip < k));  j = min(dip(dip > k));
if ~isempty(i) && ~isempty(j), b.fnbw = rad2deg(theta(j) - theta(i)); end
rest = U;  if isempty(i), i = 1; end, if isempty(j), j = n; end
rest(i:j) = 0;  if any(rest > 1e-20*top), b.sll = 10*log10(max(rest)/top); end
end
