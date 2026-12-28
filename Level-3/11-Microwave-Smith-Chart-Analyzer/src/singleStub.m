function s = singleStub(ZL, Z0, kind)
%SINGLESTUB  Both solutions of a single-stub match on a lossless line.
%   KIND = 'shunt' or 'series' stub. All lengths in wavelengths: s.d from the
%   load to the stub, s.open and s.short length of the open or shorted stub.
arguments
    ZL (1,1) double
    Z0 (1,1) double {mustBePositive}
    kind (1,:) char {mustBeMember(kind, {'shunt', 'series'})} = 'shunt'
end
if real(ZL) <= 0, error('singleStub:load', 'The load must have a positive resistance.'); end
u = ZL/Z0;  if strcmp(kind, 'shunt'), u = 1/u; end                              % both cases: real part must become 1
% Re{(u + jt)/(1 + jut)} = 1 with t = tan(beta d) is a quadratic in t
r = real(u);  x = imag(u);  a = r^2 + x^2 - r;  b = -2*x;  c = 1 - r;
if abs(a) < 1e-12, t = [-c/b, Inf];  if b == 0, t = [0 Inf]; end               % r = |u|^2: one solution is a quarter wave
else, D = sqrt(max(b^2 - 4*a*c, 0));  t = (-b + [1 -1]*D)/(2*a); end
s.d = mod(atan(t)/(2*pi), 0.5);
v = inputImpedance(u, 1, 2i*pi*s.d);  B = -imag(v);                             % reactive part the stub must supply
% shunt: open stub j tan, shorted -j cot; series: shorted j tan, open -j cot
tan_ = mod(atan(B)/(2*pi), 0.5);  cot_ = mod(atan2(1, -B)/(2*pi), 0.5);
if strcmp(kind, 'shunt'), s.open = tan_;  s.short = cot_; else, s.short = tan_;  s.open = cot_; end
s.kind = kind;  s.ZL = ZL;  s.Z0 = Z0;
end
