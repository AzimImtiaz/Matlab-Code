function p = rlcParameters(R, L, C, topology)
%RLCPARAMETERS Natural frequency, damping ratio and response type.
%   TOPOLOGY is 'series'   (alpha = R/(2L)) or
%               'parallel' (alpha = 1/(2RC)).
%   Fields: omega0, alpha, zeta, omegaD, roots, type.
arguments
    R (1,1) double {mustBeNonnegative, mustBeFinite}
    L (1,1) double {mustBePositive, mustBeFinite}
    C (1,1) double {mustBePositive, mustBeFinite}
    topology (1,:) char {mustBeMember(topology, {'series','parallel'})}
end
p.omega0 = 1 / sqrt(L * C);
if strcmp(topology, 'series')
    p.alpha = R / (2 * L);
else
    if R == 0
        error('Rlc:shortCircuit', 'R = 0 short-circuits a parallel RLC circuit.');
    end
    p.alpha = 1 / (2 * R * C);
end
p.zeta = p.alpha / p.omega0;
p.omegaD = p.omega0 * sqrt(max(0, 1 - p.zeta^2));
root = sqrt(complex(p.alpha^2 - p.omega0^2));
p.roots = [-p.alpha + root, -p.alpha - root];
p.type = dampingType(p.zeta);
end
