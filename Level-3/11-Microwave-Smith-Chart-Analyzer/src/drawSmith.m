function ax = drawSmith(ax, options)
%DRAWSMITH  Smith chart grid: circles of constant r (or g) and x (or b).
arguments
    ax
    options.admittance (1,1) logical = false
    options.color (1,3) double = [0.72 0.72 0.72]
    options.labels (1,1) logical = true
end
hold(ax, 'on');  s = 1 - 2*options.admittance;  a = linspace(0, 2*pi, 361);
for r = [0 0.2 0.5 1 2 5]
    w = 0.6 + (r == 0) + 0.4*(r == 1);
    plot(ax, s*(r + cos(a))/(1 + r), sin(a)/(1 + r), 'Color', options.color, 'LineWidth', w, 'HandleVisibility', 'off');
    if options.labels && r > 0, text(ax, s*(r - 1)/(r + 1), 0, sprintf('%g', r), 'FontSize', 7, 'Color', [0.45 0.45 0.45], 'VerticalAlignment', 'top', 'HorizontalAlignment', 'left'); end
end
r = [0 logspace(-2.5, 3, 200)];
for x = [0.2 0.5 1 2 5]
    for sgn = [1 -1]
        g = s*(r + 1i*sgn*x - 1)./(r + 1i*sgn*x + 1);  plot(ax, real(g), imag(g), 'Color', options.color, 'LineWidth', 0.6, 'HandleVisibility', 'off');
        if options.labels, text(ax, 1.08*real(g(1)), 1.08*imag(g(1)), sprintf('%+gj', sgn*x), 'FontSize', 7, 'Color', [0.45 0.45 0.45], 'HorizontalAlignment', 'center'); end
    end
end
plot(ax, [-1 1], [0 0], 'Color', options.color, 'LineWidth', 0.6, 'HandleVisibility', 'off');
axis(ax, 'equal');  axis(ax, 'off');  xlim(ax, [-1.15 1.15]);  ylim(ax, [-1.15 1.15]);
end
