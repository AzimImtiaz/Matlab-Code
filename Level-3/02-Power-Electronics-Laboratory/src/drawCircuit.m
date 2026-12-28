function drawCircuit(ax, parts, name)
%DRAWCIRCUIT  Draw a schematic from rows {type, [x1 y1], [x2 y2], label}.
%   Types: 'wire', 'R', 'L', 'C', 'V' (source), 'AC', 'S' (MOSFET as switch),
%   'D' (diode, conducts from the first to the second point), 'T' (thyristor),
%   'dot' (junction) and 'text'.
hold(ax, 'on');  axis(ax, 'equal', 'off');
title(ax, name);
line_ = @(P) plot(ax, P(1,:), P(2,:), 'k', 'LineWidth', 1.3);
for k = 1:size(parts, 1)
    [type, a, b, label] = parts{k, :};
    a = a(:);  b = b(:);
    if strcmp(type, 'dot'),  plot(ax, a(1), a(2), 'k.', 'MarkerSize', 13);  continue, end
    if strcmp(type, 'text'), text(ax, a(1), a(2), label, 'HorizontalAlignment', 'center');  continue, end
    len = norm(b - a);  e = (b - a)/len;  nrm = [-e(2); e(1)];
    at = @(s, h) a + e*(len/2 + s) + nrm*h;      % local coordinates about the centre
    body = 0.3;
    switch type
        case 'wire', line_([a b]);  continue
        case 'R'
            s = linspace(-body, body, 9);  h = 0.11*[0 1 -1 1 -1 1 -1 1 0];
            line_(at(s, h));
        case 'L'
            u = linspace(0, 4*pi, 121);
            line_(at(linspace(-body, body, 121), 0.13*abs(sin(u))));
        case 'C'
            body = 0.06;
            line_(at([-body -body], [-0.2 0.2]));  line_(at([body body], [-0.2 0.2]));
        case {'V', 'AC'}
            body = 0.22;  u = linspace(0, 2*pi, 60);
            line_(at(body*cos(u), body*sin(u)));
            c = at(0, 0);  mark = '\pm';  if strcmp(type, 'AC'), mark = '\sim'; end
            text(ax, c(1), c(2), mark, 'HorizontalAlignment', 'center', 'FontSize', 13);
        case 'S'
            body = 0.25;
            line_(at([-body body*0.9], [0 0.22]));
            plot(ax, [1 0]*at(-body, 0), [0 1]*at(-body, 0), 'ko', 'MarkerSize', 4, 'MarkerFaceColor', 'w');
            plot(ax, [1 0]*at(body, 0), [0 1]*at(body, 0), 'ko', 'MarkerSize', 4, 'MarkerFaceColor', 'w');
        case {'D', 'T'}
            body = 0.14;
            P = at([-body -body body], [-0.15 0.15 0]);
            patch(ax, P(1,:), P(2,:), 'w', 'LineWidth', 1.3);
            line_(at([body body], [-0.15 0.15]));
            if strcmp(type, 'T'), line_(at([body body + 0.14], [0 -0.16])); end
    end
    line_([a at(-body, 0)]);  line_([at(body, 0) b]);
    c = at(0, 0.36);
    if abs(e(1)) < 0.5, c = at(0, -0.4); end
    text(ax, c(1), c(2), label, 'HorizontalAlignment', 'center', 'FontSize', 10);
end
end
