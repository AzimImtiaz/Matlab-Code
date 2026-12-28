function mu = mobility(carrier, N, T)
%MOBILITY  Mobility in silicon in m^2/(V s), model of Arora et al. (1982).
%   N total doping in m^-3, T in K (about 200 to 500 K).
arguments
    carrier (1,1) char {mustBeMember(carrier, {'n', 'p'})}
    N double {mustBeNonnegative}
    T double {mustBePositive} = 300
end
t = T/300;  N = N*1e-6;                           % the published fit uses cm^-3
if carrier == 'n', a = [88, 7.4e8, -2.33, 1.26e17]; else, a = [54.3, 1.36e8, -2.23, 2.35e17]; end
mu = 1e-4*(a(1)*t.^-0.57 + a(2)*T.^a(3)./(1 + N./(a(4)*t.^2.4).*0.88.*t.^-0.146));
end
