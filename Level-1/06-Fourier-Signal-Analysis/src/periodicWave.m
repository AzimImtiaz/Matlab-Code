function x = periodicWave(type, t, T, A)
%PERIODICWAVE Standard periodic waveforms, written without toolbox functions.
%   'square'    +A for the first half period, -A for the second
%   'sawtooth'  rises from 0 to A at T/2, jumps to -A, rises back to 0
%   'triangle'  +A at t = 0, -A at t = T/2
%   'halfwave'  half-wave rectified A*sin(2*pi*t/T)
%   'fullwave'  full-wave rectified A*sin(2*pi*t/T); T is the supply period
arguments
    type (1,:) char
    t double {mustBeFinite}
    T (1,1) double {mustBePositive, mustBeFinite}
    A (1,1) double {mustBeFinite}
end
u = mod(t/T, 1);                       % position inside the period, 0..1
switch type
    case 'square',   x = A * (1 - 2*(u >= 0.5));
    case 'sawtooth', x = 2*A * (u - (u >= 0.5));
    case 'triangle', x = A * (4*abs(u - 0.5) - 1);
    case 'halfwave', x = A * max(sin(2*pi*u), 0);
    case 'fullwave', x = A * abs(sin(2*pi*u));
    otherwise
        error('Fourier:unknownWave', 'Unknown waveform "%s".', type);
end
end
