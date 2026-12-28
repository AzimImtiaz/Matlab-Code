function d = distributor(length_, r, taps, uniform, Va, Vb)
%DISTRIBUTOR  Two-wire DC distributor fed at one or both ends.
%   LENGTH_ in m, R loop resistance in ohm/m, TAPS = [position current; ...],
%   UNIFORM load in A/m, feeding voltages VA and VB (NaN: open end). For a
%   ring main open the ring at the feeder and use VB = VA.
%   Exact solution: the current is piecewise linear, the voltage its integral.
arguments
    length_ (1,1) double {mustBePositive}
    r (1,1) double {mustBePositive}
    taps (:,2) double
    uniform (1,1) double {mustBeNonnegative}
    Va (1,1) double
    Vb (1,1) double = NaN
end
if any(taps(:,1) < 0 | taps(:,1) > length_), error('distributor:position', 'A tap lies outside the distributor.'); end
total = sum(taps(:,2)) + uniform*length_;
moment = sum(taps(:,1).*taps(:,2)) + uniform*length_^2/2;                      % about end A
if isnan(Vb), Ia = total;  Ib = 0;
else, Ib = moment/length_ - (Va - Vb)/(r*length_);  Ia = total - Ib; end
d.Ia = Ia;  d.Ib = Ib;
d.current = @(x) Ia - uniform*x - sum(taps(:,2).*(taps(:,1) < x), 1);
d.voltage = @(x) Va - r*(Ia*x - uniform*x.^2/2 - sum(taps(:,2).*max(x - taps(:,1), 0), 1));
x = unique([linspace(0, length_, 5001), taps(:,1).']);  v = d.voltage(x);
[d.minimum, k] = min(v);  d.position = x(k);  d.x = x;  d.v = v;
d.loss = Va*Ia - sum(taps(:,2).'.*d.voltage(taps(:,1).')) - uniform*trapz(x, v);
if Ib ~= 0, d.loss = d.loss + Vb*Ib; end
end
