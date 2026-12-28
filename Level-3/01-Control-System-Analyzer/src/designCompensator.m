function [C, info] = designCompensator(kind, G, K, pmTarget)
%DESIGNCOMPENSATOR  Lead or lag compensator for the plant G with DC gain K.
%   lead: K(1 + aTs)/(1 + Ts), a > 1, phase added at the new crossover
%   lag:  K(1 + Ts)/(1 + aTs), a > 1, gain reduced so the crossover moves down
%   K comes from the steady-state error; PMTARGET is the phase margin [deg].
arguments
    kind (1,:) char {mustBeMember(kind, {'lead', 'lag'})}
    G (1,1) struct
    K (1,1) double {mustBePositive}
    pmTarget (1,1) double {mustBePositive, mustBeLessThan(pmTarget, 90)}
end
KG = connectTf('series', G, makeTf(K, 1));
build = @(x) candidate(kind, KG, K, pmTarget, x);
if strcmp(kind, 'lead')                         % unknown: maximum phase of the network
    f = @(phi) marginOf(G, build(phi)) - pmTarget;
    grid = 1:2:75;
else                                            % unknown: allowance for the lag's own phase
    f = @(extra) marginOf(G, build(extra)) - pmTarget;
    grid = 1:0.5:20;
end
v = arrayfun(f, grid);
i = find(v(1:end-1) < 0 & v(2:end) >= 0, 1);
if isempty(i)
    error('designCompensator:target', 'A single %s network cannot reach %g degrees.', kind, pmTarget);
end
x = fzero(f, grid([i i+1]));
[C, info] = build(x);
end

function [C, info] = candidate(kind, KG, K, pmTarget, x)
range = [-3 5];
if strcmp(kind, 'lead')
    a = (1 + sind(x))/(1 - sind(x));
    wc = 10^fzero(@(q) log(abs(evalTf(KG, 1i*10^q))*sqrt(a)), range);
    T = 1/(wc*sqrt(a));
    C = makeTf(K*[a*T 1], [T 1]);
else
    wc = 10^fzero(@(q) phaseOf(KG, 10^q) + 180 - pmTarget - x, range);
    a = abs(evalTf(KG, 1i*wc));                 % attenuation needed at wc
    T = 10/wc;                                  % zero one decade below crossover
    C = makeTf(K*[T 1], [a*T 1]);
end
info = struct('a', a, 'T', T, 'wc', wc, 'x', x);
end

function p = phaseOf(G, w), [~, p] = loopFrequency(G, w); end
function pm = marginOf(G, C), pm = loopMargins(connectTf('series', C, G)).pm; end
