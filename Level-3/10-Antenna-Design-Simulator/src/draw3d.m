function draw3d(ax, U, options)
%DRAW3D  Radiation pattern U(theta, phi) as a surface; radius and colour in dB.
arguments
    ax
    U (1,1) function_handle
    options.floor (1,1) double = -25
    options.top (1,1) double = pi
    options.title (1,:) char = ''
end
[P, T] = meshgrid(linspace(0, 2*pi, 121), linspace(0, options.top, 181));
u = U(T, P);  g = max(10*log10(u/max(u(:))), options.floor);  r = g - options.floor;
surf(ax, r.*sin(T).*cos(P), r.*sin(T).*sin(P), r.*cos(T), g, 'EdgeColor', 'none', 'FaceColor', 'interp');
axis(ax, 'equal');  axis(ax, 'off');  view(ax, 40, 22);  colormap(ax, parula);  clim(ax, [options.floor 0]);
cb = colorbar(ax, 'southoutside');  cb.Label.String = 'Relative intensity (dB)';  title(ax, options.title);
end
