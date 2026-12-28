function [order, beta] = kaiserDesign(attenuation, transition, fs)
%KAISERDESIGN  Order and shape of a Kaiser window from ripple and transition width.
arguments
    attenuation (1,1) double {mustBeGreaterThan(attenuation, 21)}
    transition (1,1) double {mustBePositive}
    fs (1,1) double {mustBePositive}
end
A = attenuation;
if A > 50, beta = 0.1102*(A - 8.7); else, beta = 0.5842*(A - 21)^0.4 + 0.07886*(A - 21); end
order = ceil((A - 7.95)/(2.285*2*pi*transition/fs));
order = order + mod(order, 2);                   % even order: any filter type is possible
end
