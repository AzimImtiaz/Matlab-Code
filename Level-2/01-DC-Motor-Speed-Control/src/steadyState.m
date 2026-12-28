function s = steadyState(p, V, Tload, Rext, fieldRatio)
%STEADYSTATE  Closed-form operating point for forward motoring (w > 0).
%   s = steadyState(p, V, Tload)                 armature-voltage control
%   s = steadyState(p, V, Tload, Rext)           added armature resistance
%   s = steadyState(p, V, Tload, Rext, k)        field current scaled by k
%   Inputs may be arrays of compatible size. Flux is assumed proportional
%   to field current (no saturation). Points that would need w <= 0 are NaN.
if nargin < 4, Rext = 0; end
if nargin < 5, fieldRatio = 1; end
K = p.K*fieldRatio;
R = p.Ra + Rext;

% Set both derivatives to zero and eliminate ia.
s.w  = (K.*V - R.*(Tload + p.Tf))./(K.^2 + R*p.B);
s.w(s.w <= 0) = NaN;
s.ia = (Tload + p.Tf + p.B*s.w)./K;
s.Ea = K.*s.w;

s.Pin     = V.*s.ia + p.Vf*p.If*fieldRatio;    % field fed from rheostat/supply
s.Pshaft  = Tload.*s.w;
s.PcuA    = R.*s.ia.^2;
s.Pfield  = p.Vf*p.If*fieldRatio;
s.Pfric   = (p.Tf + p.B*s.w).*s.w;
s.eff     = s.Pshaft./s.Pin;
end
