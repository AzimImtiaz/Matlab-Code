function p = patchDesign(f, er, h, R0)
%PATCHDESIGN  Rectangular microstrip patch, transmission-line/cavity model.
%   F in Hz, substrate ER and height H in m. Returns W, L, effective
%   permittivity, extension dL, edge resistance, the inset depth y0 for the feed
%   resistance R0 and the pattern functions p.E(theta), p.H(theta), theta from
%   the normal. Analytical design only, TM010 mode, infinite ground plane.
arguments
    f (1,1) double {mustBePositive}
    er (1,1) double {mustBeGreaterThanOrEqual(er, 1)}
    h (1,1) double {mustBePositive}
    R0 (1,1) double {mustBePositive} = 50
end
c = 299792458;  lam = c/f;  k = 2*pi/lam;
if h > 0.1*lam/sqrt(er), error('patchDesign:height', 'The substrate is too thick for this model.'); end
p.W = lam/2*sqrt(2/(er + 1));
p.eff = (er + 1)/2 + (er - 1)/2/sqrt(1 + 12*h/p.W);
p.dL = 0.412*h*(p.eff + 0.3)*(p.W/h + 0.264)/((p.eff - 0.258)*(p.W/h + 0.8));
p.L = lam/(2*sqrt(p.eff)) - 2*p.dL;
[x, w] = gaussNodes(80);  t = pi/2*(x + 1);       % slot conductances
g = @(t) (sin(k*p.W/2*cos(t))./cos(t)).^2.*sin(t).^3;
p.G1 = pi/2*w.'*g(t)/(120*pi^2);  p.G12 = pi/2*w.'*(g(t).*besselj(0, k*p.L*sin(t)))/(120*pi^2);
p.edge = 1/(2*(p.G1 + p.G12));                    % resistance at the radiating edge
p.y0 = NaN;  if R0 <= p.edge, p.y0 = p.L/pi*acos(sqrt(R0/p.edge)); end
sinc_ = @(x) sin(x + (x == 0)*eps)./(x + (x == 0)*eps);  Le = p.L + 2*p.dL;
p.E = @(t) abs(sinc_(k*h/2*sin(t)).*cos(k*Le/2*sin(t)));
p.H = @(t) abs(cos(t).*sinc_(k*p.W/2*sin(t)));
% full field of the two slots (patch in the xy plane, L along x), upper half space
s = @(t, ph) sinc_(k*h/2*sin(t).*cos(ph)).*sinc_(k*p.W/2*sin(t).*sin(ph)).*cos(k*Le/2*sin(t).*cos(ph));
p.U = @(t, ph) s(t, ph).^2.*(cos(ph).^2 + (cos(t).*sin(ph)).^2);
p.D = directivity(p.U, 'half', true);
p.bandwidth = 3.77*(er - 1)/er^2*(p.W/p.L)*(h/lam);                           % VSWR < 2, estimate for thin substrates
end
