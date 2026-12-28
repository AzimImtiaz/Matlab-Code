function [A, b] = assembleSystem(g)
%ASSEMBLESYSTEM  Finite-volume equations A*V = b for all nodes [C/m].
%   Gauss's law for a box of side h around each node. The flux between two
%   neighbours is e*(V1 - V2), with e the mean of the two cells beside the
%   link. Cells outside the grid have e = 0, which makes edges insulating.
[ny, nx] = size(g.V);
e = zeros(ny + 1, nx + 1);                      % cells with a border of zeros
e(2:ny, 2:nx) = g.e0*g.er;
right = (e(1:ny, 2:nx) + e(2:ny+1, 2:nx))/2;    % links (i,j)-(i,j+1)
up    = (e(2:ny, 1:nx) + e(2:ny, 2:nx+1))/2;    % links (i,j)-(i+1,j)
id = reshape(1:nx*ny, ny, nx);
p = [reshape(id(:,1:end-1), [], 1); reshape(id(1:end-1,:), [], 1)];
q = [reshape(id(:,2:end), [], 1);   reshape(id(2:end,:), [], 1)];
w = [right(:); up(:)];
n = nx*ny;
A = sparse([p; q; p; q], [q; p; p; q], [-w; -w; w; w], n, n);
box = conv2(ones(ny - 1, nx - 1), ones(2))/4;   % part of the box in the grid
b = g.rho(:).*box(:)*g.h^2;
end
