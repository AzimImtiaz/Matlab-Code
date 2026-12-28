function app = measurementApp(visible)
%MEASUREMENTAPP  Small virtual instrument for the Pt100 chain.
%   APP = MEASUREMENTAPP() opens a window: choose the true temperature, the
%   connection, the averaging and the ADC and read the displayed value.
%   MEASUREMENTAPP(false) builds it invisibly, which the tests use.
if nargin < 1, visible = true; end
app.fig = uifigure('Name', 'Virtual temperature instrument', 'Position', [100 100 960 440], 'Visible', visible);
g = uigridlayout(app.fig, [7 3]);  g.ColumnWidth = {170, 150, '1x'};  g.ColumnSpacing = 45;  g.RowHeight = [repmat({30}, 1, 6), {'1x'}];
row = @(k, text) place(uilabel(g, 'Text', text), k, 1);
row(1, 'True temperature (degC)');  app.T = place(uispinner(g, 'Limits', [-200 380], 'Value', 100, 'Step', 10), 1, 2);
row(2, 'Connection');               app.wires = place(uidropdown(g, 'Items', {'2 wires', '4 wires'}, 'ItemsData', [2 4], 'Value', 4), 2, 2);
row(3, 'Samples averaged');         app.average = place(uidropdown(g, 'Items', {'1', '10', '20', '100'}, 'ItemsData', [1 10 20 100], 'Value', 20), 3, 2);
row(4, 'ADC resolution');           app.bits = place(uidropdown(g, 'Items', {'8 bits', '12 bits', '16 bits'}, 'ItemsData', [8 12 16], 'Value', 12), 4, 2);
row(5, '50 Hz pick-up (mV)');       app.pickup = place(uispinner(g, 'Limits', [0 100], 'Value', 20, 'Step', 10), 5, 2);
app.reading = place(uilabel(g, 'Text', '', 'FontSize', 20, 'FontWeight', 'bold'), 6, [1 2]);
app.axes = uiaxes(g);  app.axes.Layout.Row = [1 7];  app.axes.Layout.Column = 3;
title(app.axes, '50 repeated readings');  xlabel(app.axes, 'Reading number');  ylabel(app.axes, 'Error (K)');  grid(app.axes, 'on');
app.update = @update;
for c = {app.T, app.wires, app.average, app.bits, app.pickup}, c{1}.ValueChangedFcn = @(~, ~) update(); end
update();
    function y = update()
        s = struct('wires', app.wires.Value, 'average', app.average.Value, 'bits', app.bits.Value, 'pickup', app.pickup.Value/1000);
        y = measurementChain(repmat(app.T.Value, 1, 50), s);
        app.reading.Text = sprintf('%.2f degC  (s = %.3f K)', mean(y), std(y));
        plot(app.axes, 1:50, y - app.T.Value, '.-');  yline(app.axes, 0);
    end
end

function h = place(h, r, c), h.Layout.Row = r;  h.Layout.Column = c; end
