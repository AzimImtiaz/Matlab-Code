function q = trackingMetrics(r, b, tEvent, tNext)
%TRACKINGMETRICS  Behaviour between two events: settling time and oscillation.
%   settling: time until the mean power of a tracker period stays above 98 %
%   of the available power [s]. ripple: peak-to-peak PV power over the last
%   0.2 s relative to the maximum [%]. final: mean power there over maximum [%].
ns = round(b.Ts/(r.t(2) - r.t(1)));
use = r.t >= tEvent - 1e-9 & r.t < tNext - 1e-9;
P = reshape(r.P(use), ns, []);  A = reshape(r.Pavailable(use), ns, []);
good = mean(P)./mean(A) > 0.98;
last = find(~good, 1, 'last');
if isempty(last), q.settling = 0;
elseif last == numel(good), q.settling = NaN;
else, q.settling = last*b.Ts; end
tail = r.t >= tNext - 0.2 & r.t < tNext - 1e-9;
q.ripple = 100*(max(r.P(tail)) - min(r.P(tail)))/r.Pavailable(find(tail, 1));
q.final = 100*mean(r.P(tail))/mean(r.Pavailable(tail));
q.efficiency = 100*sum(r.P(use))/sum(r.Pavailable(use));
end
