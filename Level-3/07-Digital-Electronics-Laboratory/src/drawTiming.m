function drawTiming(ax, waves, labels, tEnd, unit)
%DRAWTIMING  Timing diagram. WAVES is a cell array of [time value] lists.
hold(ax, 'on');  c = portfolioColours();  n = numel(waves);
for k = 1:n
    w = [waves{k}; tEnd, waves{k}(end, 2)];
    [x, y] = stairs(w(:,1), w(:,2));
    plot(ax, x, 0.7*y + n - k, 'Color', c(1,:));
end
yticks(ax, (0:n-1) + 0.35);  yticklabels(ax, fliplr(labels));  ylim(ax, [-0.2 n]);  xlim(ax, [0 tEnd]);
ax.YGrid = 'off';  xlabel(ax, sprintf('Time (%s)', unit));
end
