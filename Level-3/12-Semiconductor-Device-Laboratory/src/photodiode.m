function r = photodiode(wavelength, W, Lp, options)
%PHOTODIODE  Quantum efficiency and responsivity of a silicon p-i-n diode.
%   W width of the depletion layer, LP diffusion length behind it (m).
%   Absorption of silicon at 300 K after M. A. Green (2008), interpolated.
arguments
    wavelength double {mustBePositive}
    W (1,1) double {mustBePositive} = 20e-6
    Lp (1,1) double {mustBeNonnegative} = 20e-6
    options.reflection (1,1) double {mustBeInRange(options.reflection, 0, 1)} = 0.05
    options.dead (1,1) double {mustBeNonnegative} = 0.1e-6
end
if any(wavelength < 400e-9 | wavelength > 1100e-9), error('photodiode:range', 'Data exist only from 400 to 1100 nm.'); end
c = constants();  nm = 400:100:1100;  a = [9.52e4 1.11e4 4.14e3 1.90e3 850 306 64 3.5]*100;              % 1/m
r.alpha = exp(interp1(nm, log(a), wavelength*1e9, 'pchip'));
r.efficiency = (1 - options.reflection)*exp(-r.alpha*options.dead).*(1 - exp(-r.alpha*W)./(1 + r.alpha*Lp));
r.responsivity = r.efficiency.*wavelength*c.q/(c.h*c.c);
end
