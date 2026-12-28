function flux = sphereFlux(q, position, radius)
%SPHEREFLUX Electric flux through a sphere centred on the origin (V*m).
%   Integrates E.n over the surface with the midpoint rule. Gauss's law
%   says the answer is (charge inside)/eps0.
arguments
    q (:,1) double
    position (:,3) double
    radius (1,1) double {mustBePositive}
end
nU = 200;  nPhi = 200;                   % u = cos(theta) gives equal areas
u = -1 + ((1:nU) - 0.5)*2/nU;
phi = ((1:nPhi) - 0.5)*2*pi/nPhi;
[U, PHI] = meshgrid(u, phi);
nx = sqrt(1 - U.^2).*cos(PHI);
ny = sqrt(1 - U.^2).*sin(PHI);
[Ex, Ey, Ez] = pointChargeField(q, position, radius*nx, radius*ny, radius*U);
flux = sum(Ex.*nx + Ey.*ny + Ez.*U, 'all') * radius^2 * (2/nU) * (2*pi/nPhi);
end
