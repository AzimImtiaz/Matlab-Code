function drawBusCycle(ax, kind, waits)
%DRAWBUSCYCLE  Minimum-mode bus cycle of the 8086: 'read' or 'write'.
%   Timing in clock states T1-T4 after the data sheet, simplified: delays
%   inside a state are not to scale. WAITS adds wait states after T3.
n = 4 + waits;  read_ = strcmp(kind, 'read');
hold(ax, 'on');  grid(ax, 'off');
names = {'CLK', 'M/IO', 'ALE', 'AD15-AD0', 'RD', 'WR', 'DT/R', 'DEN'};
c = portfolioColours();
e = n - 1;                                       % data phase ends in T4
level = {[], [0 1; n 1], [0 0; 0.1 1; 0.6 0; n 0], [], ...
    [0 1; 1.3 1-read_; e+0.3 1; n 1], [0 1; 1.1 read_; e+0.3 1; n 1], [0 1-read_; n 1-read_], ...
    [0 1; 1.2+0.2*read_ 0; e+0.5 1; n 1]};
for k = 1:numel(names)
    y = 1.5*(numel(names) - k);
    text(ax, -0.15, y + 0.5, names{k}, 'HorizontalAlignment', 'right');
    switch k
        case 1, x = reshape([0:0.5:n-0.5; 0.5:0.5:n], 1, []);
                v = reshape(repmat(repmat([1 0], 1, n), 2, 1), 1, []);
                plot(ax, x, y + v, 'Color', c(1,:));
        case 4
            box_(ax, 0.1, 1, y, 'address', c(2,:));
            if read_, box_(ax, e - 0.4, e + 0.35, y, 'data in', c(3,:));
            else, box_(ax, 1.05, e + 0.6, y, 'data out', c(3,:)); end
        otherwise
            p = level{k};  [x, v] = stairs(p(:,1), p(:,2));  plot(ax, x, y + v, 'Color', c(1,:));
    end
end
labels = [{'T1', 'T2', 'T3'}, repmat({'Tw'}, 1, waits), {'T4'}];
for k = 0:n
    plot(ax, [k k], [-0.3 1.5*numel(names)], ':', 'Color', 0.7*[1 1 1], 'LineWidth', 0.8);
    if k < n, text(ax, k + 0.5, 1.5*numel(names) + 0.1, labels{k+1}, 'HorizontalAlignment', 'center'); end
end
axis(ax, 'off');  xlim(ax, [-1.1 n]);  ylim(ax, [-0.4 1.5*numel(names) + 0.6]);
t = {'write', 'read'};
title(ax, sprintf('Memory %s cycle, %d wait state(s)', t{read_ + 1}, waits));
end

function box_(ax, a, b, y, name, colour)
s = 0.06;
patch(ax, [a a+s b-s b b-s a+s], y + [0.5 1 1 0.5 0 0], colour, 'FaceAlpha', 0.25, 'EdgeColor', colour);
text(ax, (a + b)/2, y + 0.5, name, 'HorizontalAlignment', 'center', 'FontSize', 9);
end
