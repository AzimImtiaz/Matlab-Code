function m = stabilityMargins(L)
%STABILITYMARGINS  Phase and gain margin of a loop whose gain falls steadily.
%   m.fc, m.pm: crossover frequency [Hz] and phase margin [deg].
%   m.f180, m.gm: frequency of -180 deg and gain margin [dB]; Inf if never reached.
range = [-3 12];                                % log10 of the search range in Hz
m = struct('fc', NaN, 'pm', Inf, 'f180', Inf, 'gm', Inf);
if L.T0 > 1
    m.fc = 10^fzero(@(x) log(abs(loopGain(L, 10^x))), range);
    m.pm = 180 + loopPhase(L, m.fc);
end
if loopPhase(L, 10^range(2)) < -180 - 1e-3
    m.f180 = 10^fzero(@(x) loopPhase(L, 10^x) + 180, range);
    m.gm = -20*log10(abs(loopGain(L, m.f180)));
end
end
