function [D, P] = directivity(U, options)
%DIRECTIVITY  Numerical directivity of a radiation intensity U(theta, phi).
%   D = 4 pi Umax / P with P = integral of U over the sphere. Gauss points in
%   cos(theta), equal steps in phi. half = true: radiation only above ground
%   (theta <= pi/2).
arguments
    U (1,1) function_handle
    options.nodes (1,1) double {mustBeInteger, mustBePositive} = 160
    options.half (1,1) logical = false
end
[x, w] = gaussNodes(options.nodes);  m = 2*options.nodes;  phi = (0:m-1)*2*pi/m;
if options.half, x = (x + 1)/2;  w = w/2; end
[PH, T] = meshgrid(phi, acos(x));  u = U(T, PH);
P = 2*pi/m*sum(w.'*u);
top = pi/(1 + options.half);  [PG, TG] = meshgrid(linspace(0, 2*pi, 181), linspace(0, top, 361));
D = 4*pi*max(U(TG, PG), [], 'all')/P;
end
