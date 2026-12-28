function [D, s] = trackIncremental(s, v, i, b)
%TRACKINCREMENTAL  Incremental conductance: at the maximum, dI/dV = -I/V.
%   The duty cycle is held while the condition is met within 15 %, which is
%   about one step on either side of the maximum, so the steady state does
%   not oscillate. While it is held, dV = 0 and slow changes of temperature
%   stay invisible. After ten held samples one trial step is therefore made.
if isempty(s)                                    % first sample: one trial step
    D = b.D0 + b.dD;  s = struct('D', D, 'v', v, 'i', i, 'held', 0);  return
end
dv = v - s.v;  di = i - s.i;
if i < b.iMin                                    % open circuit: dV = dI = 0 would look like
    move = 1;                                    % a maximum, so lower the voltage instead
elseif abs(dv) < 0.02*b.dD*b.Vbus                % voltage unchanged since last sample
    if abs(di) < 0.01*i, move = 0; else, move = -sign(di); end
else
    e = (di/dv + i/v)/(i/v);                     % > 0: left of the maximum
    if abs(e) < 0.15, move = 0; else, move = -sign(e); end
end
held = (s.held + 1)*(move == 0);
if held >= 10, move = 1;  held = 0; end
D = min(max(s.D + b.dD*move, b.range(1)), b.range(2));
s = struct('D', D, 'v', v, 'i', i, 'held', held);
end
