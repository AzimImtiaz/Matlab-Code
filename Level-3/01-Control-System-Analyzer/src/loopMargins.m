function m = loopMargins(L)
%LOOPMARGINS  Smallest gain margin [dB] and phase margin [deg] of the loop L.
%   Fields: gm, wpc (phase crossover), pm, wgc (gain crossover) [rad/s], and
%   Ms, the largest sensitivity |1/(1+L)|. Margins are Inf if never crossed.
r = abs([roots(L.den); roots(L.num)]);  r = r(r > 1e-9);
if isempty(r), r = 1; end
gainRate = abs(L.num(1))^(1/max(numel(L.den) - numel(L.num), 1));
w = logspace(log10(min([r; gainRate])) - 3, log10(max([r; gainRate])) + 3, 20000);
[mag, phase] = loopFrequency(L, w);
m = struct('gm', Inf, 'wpc', NaN, 'pm', Inf, 'wgc', NaN, 'Ms', max(abs(1./(1 + evalTf(L, 1i*w)))));
for i = find(diff(sign(log(mag))) ~= 0)
    x = fzero(@(x) log(first(L, 10^x)), log10(w([i i+1])));
    pm = mod(second(L, 10^x) + 360, 360) - 180;     % distance to -180 degrees
    if abs(pm) < abs(m.pm), m.pm = pm;  m.wgc = 10^x; end
end
for turn = -180:-360:-900
    for i = find(diff(sign(phase - turn)) ~= 0)
        x = fzero(@(x) second(L, 10^x) - turn, log10(w([i i+1])));
        gm = -20*log10(first(L, 10^x));
        if abs(gm) < abs(m.gm), m.gm = gm;  m.wpc = 10^x; end
    end
end
end

function a = first(L, w),  a = loopFrequency(L, w);  end
function b = second(L, w), [~, b] = loopFrequency(L, w);  end
