function [I, region] = mosCurrent(m, VGS, VDS, VSB, model)
%MOSCURRENT  Drain current. 'square' is the textbook square law, 'ekv' a smooth
%   model for all regions including weak inversion (Enz, Krummenacher, Vittoz).
%   REGION: 1 cut-off, 2 linear, 3 saturation.
if nargin < 4, VSB = 0; end
if nargin < 5, model = 'square'; end
Vov = VGS - m.Vth(VSB);  region = 1 + (Vov > 0) + (Vov > 0 & VDS >= Vov);
switch model
    case 'square'
        v = min(VDS, max(Vov, 0));                % saturates at VDS = Vov
        I = m.K*(max(Vov, 0).*v - v.^2/2).*(1 + m.lambda*VDS);
    case 'ekv'
        f = @(x) log1p(exp(min(x/2, 300))).^2;  VP = Vov/m.n;
        I = 2*m.n*m.K*m.Vt^2*(f(VP/m.Vt) - f((VP - VDS)/m.Vt)).*(1 + m.lambda*VDS);
    otherwise, error('mosCurrent:model', 'Use "square" or "ekv".');
end
end
