function ax = drawPolar(layout, tile, theta, U, options)
%DRAWPOLAR  Polar plot of power patterns in dB, one row of U per curve.
arguments
    layout
    tile (1,1) double
    theta (1,:) double
    U double
    options.floor (1,1) double = -30
    options.labels cell = {}
    options.title (1,:) char = ''
end
ax = polaraxes(layout);  ax.Layout.Tile = tile;  hold(ax, 'on');  hue = portfolioColours();
for k = 1:size(U, 1)
    h = polarplot(ax, theta, max(10*log10(U(k,:)/max(U(k,:))), options.floor), 'Color', hue(k,:), 'LineWidth', 1.4);
    if ~isempty(options.labels), h.DisplayName = options.labels{k}; end
end
ax.RLim = [options.floor 0];  ax.RTick = options.floor:10:0;  ax.RTickLabel = compose('%d dB', ax.RTick);
ax.ThetaZeroLocation = 'top';  ax.ThetaDir = 'clockwise';  title(ax, options.title);
if ~isempty(options.labels), legend(ax, 'Location', 'southoutside', 'Orientation', 'horizontal', 'NumColumns', 2); end
end
