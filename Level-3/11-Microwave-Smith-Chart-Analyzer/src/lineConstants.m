function r = lineConstants(kind, p, f)
%LINECONSTANTS  R, L, G, C per metre, Z0 and gamma of a real line.
%   'coax': P with fields a, b (inner and outer radius in m), er, tand, sigma.
%   'microstrip': P with fields w, h (m), er, tand, sigma (Hammerstad, quasi-TEM).
%   F in Hz, may be a vector. Conductor loss from the skin effect.
arguments
    kind (1,:) char {mustBeMember(kind, {'coax', 'microstrip'})}
    p (1,1) struct
    f double {mustBePositive}
end
e0 = 8.8541878128e-12;  mu0 = 4e-7*pi;  c = 1/sqrt(e0*mu0);  w = 2*pi*f;
Rs = sqrt(pi*f*mu0/p.sigma);                      % surface resistance
if strcmp(kind, 'coax')
    if p.b <= p.a, error('lineConstants:radius', 'The outer radius must be larger than the inner one.'); end
    r.C = 2*pi*e0*p.er/log(p.b/p.a)*ones(size(f));  r.G = w.*r.C*p.tand;
    r.R = Rs/(2*pi)*(1/p.a + 1/p.b);  r.L = mu0/(2*pi)*log(p.b/p.a)*ones(size(f));  r.eff = p.er;
else
    u = p.w/p.h;  r.eff = (p.er + 1)/2 + (p.er - 1)/2*(1/sqrt(1 + 12/u) + (u < 1)*0.04*(1 - u)^2);
    if u <= 1, Z = 60/sqrt(r.eff)*log(8/u + u/4);
    else, Z = 120*pi/sqrt(r.eff)/(u + 1.393 + 0.667*log(u + 1.444)); end
    v = c/sqrt(r.eff);  r.L = Z/v*ones(size(f));  r.C = ones(size(f))/(Z*v);  r.R = 2*Rs/p.w;    % strip and ground return
    r.G = w.*r.C*p.tand*p.er*(r.eff - 1)/(r.eff*(p.er - 1) + (p.er == 1));    % filling factor
end
z = r.R + 1i*w.*r.L;  y = r.G + 1i*w.*r.C;
r.Z0 = sqrt(z./y);  r.gamma = sqrt(z.*y);  r.loss = 20/log(10)*real(r.gamma);  % dB/m
r.wavelength = 2*pi./imag(r.gamma);
end
