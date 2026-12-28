function fig = newFigure(name, sizePx)
%NEWFIGURE Create a figure with the portfolio's plotting conventions.
%   FIG = NEWFIGURE(NAME, [WIDTH HEIGHT]) creates a white figure with light
%   grid lines and 1.6 pt lines. The window is hidden when MATLAB runs with
%   -batch, so scripts also work without a screen.
arguments
    name (1,:) char
    sizePx (1,2) double {mustBePositive} = [900 420]
end
visibility = 'on';
if batchStartupOptionUsed
    visibility = 'off';
end
fig = figure('Name', name, 'NumberTitle', 'off', 'Color', 'w', ...
    'Position', [80 80 sizePx], 'Visible', visibility);
set(fig, 'DefaultAxesColorOrder', portfolioColours(), ...
    'DefaultAxesXGrid', 'on', 'DefaultAxesYGrid', 'on', ...
    'DefaultAxesBox', 'off', 'DefaultAxesFontSize', 10, ...
    'DefaultAxesGridColor', [0.75 0.75 0.75], ...
    'DefaultLineLineWidth', 1.6, 'DefaultAxesNextPlot', 'add');
end
