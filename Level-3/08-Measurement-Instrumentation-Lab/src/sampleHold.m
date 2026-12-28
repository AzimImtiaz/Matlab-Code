function v = sampleHold(signal, t, options)
%SAMPLEHOLD  Voltage of a track-and-hold circuit at the end of each hold phase.
%   SIGNAL is a function handle, T the instants of the hold command in s. The
%   capacitor follows through RC during the track time; after the command it
%   droops, and the switch opens with a random jitter.
arguments
    signal (1,1) function_handle
    t (1,:) double
    options.track (1,1) double {mustBePositive} = 2e-6
    options.rc (1,1) double {mustBePositive} = 1e-7
    options.droop (1,1) double = 0               % V/s
    options.hold (1,1) double {mustBeNonnegative} = 5e-6
    options.jitter (1,1) double {mustBeNonnegative} = 0
    options.seed (1,1) double = 1
end
s = RandStream('mt19937ar', 'Seed', options.seed);
t = t + options.jitter*randn(s, size(t));
v = zeros(size(t));  last = 0;  n = 40;  h = options.track/n;  a = exp(-h/options.rc);
for k = 1:numel(t)
    c = last;                                     % exact step for a linear input piece
    for m = 1:n
        u0 = signal(t(k) - options.track + (m-1)*h);  u1 = signal(t(k) - options.track + m*h);  g = (u1 - u0)/h;
        c = (c - u0 + g*options.rc)*a + u1 - g*options.rc;
    end
    v(k) = c - options.droop*options.hold;  last = v(k);
end
end
