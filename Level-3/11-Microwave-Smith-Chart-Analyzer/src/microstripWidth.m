function w = microstripWidth(Z0, er, h)
%MICROSTRIPWIDTH  Strip width for a wanted impedance (inverse of the analysis).
p = struct('w', h, 'h', h, 'er', er, 'tand', 0, 'sigma', 5.8e7);
f = @(u) real(lineConstants('microstrip', setfield(p, 'w', u*h), 1e9).Z0) - Z0; %#ok<SFLD>
try w = h*exp(fzero(@(x) f(exp(x)), log([0.02 40]))); catch, error('microstripWidth:range', 'This impedance cannot be made on the substrate.'); end
end
