function sol = solveMesh(resistors, meshEmf)
%SOLVEMESH Solve a planar resistive circuit by mesh analysis.
%   SOL = SOLVEMESH(RESISTORS, MESHEMF) uses clockwise mesh currents.
%   RESISTORS is an N-by-3 matrix [R meshA meshB]; set meshB = 0 when the
%   resistor belongs to one mesh only. MESHEMF(k) is the net source voltage
%   that drives mesh k clockwise.
%
%   SOL fields: meshCurrent, resistorCurrent (Ia - Ib), kvlResidual, R.
arguments
    resistors (:,3) double {mustBeNonempty, mustBeFinite, mustBeNonnegative}
    meshEmf (:,1) double {mustBeNonempty, mustBeFinite}
end
R = resistors(:,1);
a = resistors(:,2);
b = resistors(:,3);
n = numel(meshEmf);
if any(R <= 0)
    error('CircuitSolver:badResistance', 'Resistance must be positive.');
end
if any(a < 1 | a > n | b > n | a == b | a ~= fix(a) | b ~= fix(b))
    error('CircuitSolver:badMesh', 'Mesh numbers must be 1..%d (or 0 for meshB).', n);
end

Rm = zeros(n);
for k = 1:numel(R)
    Rm(a(k),a(k)) = Rm(a(k),a(k)) + R(k);          % self resistance
    if b(k) > 0
        Rm(b(k),b(k)) = Rm(b(k),b(k)) + R(k);
        Rm(a(k),b(k)) = Rm(a(k),b(k)) - R(k);      % shared resistance
        Rm(b(k),a(k)) = Rm(b(k),a(k)) - R(k);
    end
end
if rcond(Rm) < 1e-14
    error('CircuitSolver:singular', 'The mesh equations have no unique solution.');
end
I = Rm \ meshEmf;

padded = [0; I];
iR = I(a) - padded(b + 1);
kvl = zeros(n, 1);                                 % emf - sum of I*R drops
for m = 1:n
    kvl(m) = meshEmf(m) - sum(R(a == m) .* iR(a == m)) + sum(R(b == m) .* iR(b == m));
end
sol = struct('meshCurrent', I, 'resistorCurrent', iR, 'kvlResidual', kvl, 'R', Rm);
end
