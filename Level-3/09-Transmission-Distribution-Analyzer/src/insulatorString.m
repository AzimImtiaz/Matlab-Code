function s = insulatorString(n, earth, guard)
%INSULATORSTRING  Voltage distribution of N equal discs.
%   EARTH is the pin-to-earth capacitance and GUARD the pin-to-line
%   capacitance, both relative to the disc capacitance. s.share holds the disc
%   voltages from the tower to the line (sum 1), s.efficiency in percent.
arguments
    n (1,1) double {mustBeInteger, mustBePositive}
    earth (1,1) double {mustBeNonnegative} = 0.1
    guard (1,1) double {mustBeNonnegative} = 0
end
v = 1;
if n > 1                                          % node equations of the capacitor network
    m = n - 1;
    Y = diag((2 + earth + guard)*ones(1, m)) - diag(ones(1, m-1), 1) - diag(ones(1, m-1), -1);
    q = guard*ones(m, 1);  q(end) = q(end) + 1;
    v = [Y\q; 1].';
end
s.share = diff([0 v]);  s.efficiency = 100/(n*max(s.share));
end
