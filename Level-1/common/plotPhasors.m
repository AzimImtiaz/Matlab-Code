function plotPhasors(ax, phasors, names, unitText)
%PLOTPHASORS Draw complex numbers as arrows from the origin.
%   PLOTPHASORS(AX, PHASORS, NAMES, UNITTEXT) draws each complex value with
%   its real part on the x-axis and imaginary part on the y-axis.
c = portfolioColours();
hold(ax, 'on');
for k = 1:numel(phasors)
    z = phasors(k);
    quiver(ax, 0, 0, real(z), imag(z), 0, 'Color', c(k,:), ...
        'LineWidth', 2, 'MaxHeadSize', 0.35, 'DisplayName', ...
        sprintf('%s = %.4g%s%.1f%s %s', names{k}, abs(z), char(8736), ...
        rad2deg(angle(z)), char(176), unitText));
end
limit = 1.15 * max(abs(phasors));
if limit == 0
    limit = 1;
end
axis(ax, 'equal');
xlim(ax, [-limit limit]);
ylim(ax, [-limit limit]);
xlabel(ax, ['Real part (' unitText ')']);
ylabel(ax, ['Imaginary part (' unitText ')']);
legend(ax, 'Location', 'southoutside');
end
