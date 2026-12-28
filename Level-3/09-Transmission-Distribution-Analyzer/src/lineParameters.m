function p = lineParameters(c, xy, f, options)
%LINEPARAMETERS  R, L, C, G per metre and phase of a transposed line.
%   C is a conductor from CONDUCTORDATA, XY the 3x2 phase positions in m.
%   Options: bundle (conductors per phase), spacing (m), temperature (degC),
%   earth (true: capacitance with image conductors), leakage (S/m).
%   Earth return and ground wires are not included.
arguments
    c (1,1) struct
    xy (3,2) double
    f (1,1) double {mustBePositive} = 50
    options.bundle (1,1) double {mustBeInteger, mustBeInRange(options.bundle, 1, 4)} = 1
    options.spacing (1,1) double {mustBePositive} = 0.45
    options.temperature (1,1) double = 50
    options.earth (1,1) logical = false
    options.leakage (1,1) double {mustBeNonnegative} = 0
end
e0 = 8.8541878128e-12;  mu0 = 4e-7*pi;  n = options.bundle;  s = options.spacing;
D = @(i, j) hypot(xy(i,1) - xy(j,1), xy(i,2) - xy(j,2));
gmd = (D(1,2)*D(2,3)*D(3,1))^(1/3);
if min([D(1,2) D(2,3) D(3,1)]) < 4*c.radius, error('lineParameters:geometry', 'The phases are too close.'); end
k = [1, 1, 1, sqrt(2)];                           % product of distances in a regular bundle
bundle = @(r) (k(n)*r*s^(n-1))^(1/n);
p.gmd = gmd;  p.gmrL = bundle(c.gmr);  p.gmrC = bundle(c.radius);
Rdc = c.Rdc20*(1 + c.alphaR*(options.temperature - 20));
m = c.radius*sqrt(1i*2*pi*f*mu0/(Rdc*pi*c.radius^2));                         % skin effect, solid round wire
p.skin = real(m/2*besseli(0, m, 1)/besseli(1, m, 1));
p.R = Rdc*p.skin/n;
p.L = mu0/(2*pi)*log(gmd/p.gmrL);
q = log(gmd/p.gmrC);
if options.earth                                  % images below the ground
    h = xy(:,2);  H = @(i, j) hypot(xy(i,1) - xy(j,1), h(i) + h(j));
    if any(h <= 0), error('lineParameters:geometry', 'Heights must be positive.'); end
    q = q - log((H(1,2)*H(2,3)*H(3,1))^(1/3)/(8*h(1)*h(2)*h(3))^(1/3));
end
p.C = 2*pi*e0/q;  p.G = options.leakage;  p.f = f;
p.z = p.R + 2i*pi*f*p.L;  p.y = p.G + 2i*pi*f*p.C;
p.Zc = sqrt(p.z/p.y);  p.gamma = sqrt(p.z*p.y);
end
