function v = diodeDetector(r, dt, RC)
%DIODEDETECTOR  Envelope detector with an ideal diode, capacitor and resistor.
%   The capacitor follows the input when it is higher and otherwise
%   discharges with time constant RC.
v = zeros(size(r));
decay = exp(-dt/RC);
v(1) = max(r(1), 0);
for k = 2:numel(r)
    v(k) = max(r(k), v(k-1)*decay);
end
end
