function c = stringCurve(m, G, T, n)
%STRINGCURVE  I-V curve of modules in series, one irradiance per module.
%   The same current flows through all modules, so their voltages add. The
%   result is stored on an equally spaced voltage grid for fast lookup.
%   c.Vmp, c.Pmp: global maximum. c.peaks: voltages of all local maxima.
arguments
    m (1,1) struct
    G (1,:) double {mustBeNonnegative}
    T (1,1) double {mustBePositive}
    n (1,1) double {mustBeInteger, mustBeGreaterThan(n, 50)} = 2000
end
top = 0;  params = cell(size(G));
[level, ~, which] = unique(G);
for k = 1:numel(level)
    params{k} = moduleAt(m, level(k), T);
    top = max(top, pvCurrent(params{k}, 0));
end
x = linspace(0, 1, n);
I = top*[x(1:end-1) 1];
for k = 1:numel(level), I = [I, pvCurrent(params{k}, 0) - 1e-3*top*[-1 0 1 2]]; end %#ok<AGROW>
I = unique(min(max(I, 0), top));
V = zeros(size(I));
for k = 1:numel(level), V = V + nnz(which == k)*pvVoltage(params{k}, I); end
[V, order] = unique(V);  I = I(order);           % V falls while I rises
c.V = linspace(0, V(end), n);
c.dV = c.V(2);
c.I = interp1([min(V(1), -1e-9) V(2:end)], I, c.V);
P = c.V.*c.I;
[c.Pmp, k] = max(P);
c.Vmp = c.V(k);  c.Imp = c.I(k);  c.Voc = V(end);
mid = 2:n-1;
k = mid(P(mid) > P(mid-1) & P(mid) >= P(mid+1));
c.peaks = c.V(k);  c.peakPower = P(k);
end
