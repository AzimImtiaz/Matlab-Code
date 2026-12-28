function g = stubReflection(s, k, ending, x, load_)
%STUBREFLECTION  Input reflection of solution K of a stub match.
%   ENDING 'open' or 'short', X = f/f0, LOAD_(x) optional load impedance.
if nargin < 5, load_ = @(x) s.ZL*ones(size(x)); end
Zd = inputImpedance(load_(x), s.Z0, 2i*pi*s.d(k)*x);
if strcmp(ending, 'open'), end_ = Inf; else, end_ = 0; end
Zs = inputImpedance(end_, s.Z0, 2i*pi*s.(ending)(k)*x);
if strcmp(s.kind, 'shunt'), Z = 1./(1./Zd + 1./Zs); else, Z = Zd + Zs; end
g = (Z - s.Z0)./(Z + s.Z0);
end
