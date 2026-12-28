function drawKmap(ax, ones_, dontCare, cover, names)
%DRAWKMAP  Karnaugh map of 3 or 4 variables with the groups of a cover.
n = numel(names);  g = [0 1 3 2];
if n == 4, rows = g;  r = 'two'; elseif n == 3, rows = [0 1];  r = 'one'; else, error('drawKmap:size', 'Three or four variables are required.'); end
k = 1 + strcmp(r, 'two');  nr = numel(rows);
hold(ax, 'on');  axis(ax, 'equal', 'off');  colour = portfolioColours();
for i = 1:nr
    text(ax, -0.15, nr - i + 0.5, sprintf('%s', char('0' + toBits(rows(i), k))), 'HorizontalAlignment', 'right');
    for j = 1:4
        m = 4*rows(i) + g(j);
        rectangle(ax, 'Position', [j-1, nr-i, 1, 1], 'EdgeColor', 0.6*[1 1 1]);
        s = '0';  if any(ones_ == m), s = '1'; elseif any(dontCare == m), s = 'X'; end
        text(ax, j - 0.5, nr - i + 0.5, s, 'HorizontalAlignment', 'center', 'FontSize', 12);
        text(ax, j - 0.08, nr - i + 0.12, sprintf('%d', m), 'HorizontalAlignment', 'right', 'FontSize', 7, 'Color', 0.55*[1 1 1]);
    end
end
for j = 1:4, text(ax, j - 0.5, nr + 0.2, char('0' + toBits(g(j), 2)), 'HorizontalAlignment', 'center'); end
text(ax, -0.2, nr + 0.45, [names(1:k) ' \\ ' names(k+1:end)], 'HorizontalAlignment', 'right', 'FontWeight', 'bold');
for q = 1:size(cover, 1)
    c = cover(q, :);
    ri = find(all(toBits(rows, k) == c(1:k) | c(1:k) == 2, 2)).';
    ci = find(all(toBits(g, 2) == c(k+1:end) | c(k+1:end) == 2, 2)).';
    d = 0.06 + 0.05*mod(q - 1, 4);
    for a = runs(ri), for b = runs(ci) %#ok<ALIGN>
        rectangle(ax, 'Position', [b(1)-1+d, nr-a(2)+d, b(2)-b(1)+1-2*d, a(2)-a(1)+1-2*d], 'Curvature', 0.3, ...
            'EdgeColor', colour(mod(q-1, 7) + 1, :), 'LineWidth', 2);
    end, end
end
xlim(ax, [-0.8 4.1]);  ylim(ax, [-0.1 nr + 0.7]);
end

function r = runs(i)                             % split a wrapped group into connected parts
cut = find(diff(i) > 1);  r = [i([1 cut + 1]); i([cut numel(i)])];
end
