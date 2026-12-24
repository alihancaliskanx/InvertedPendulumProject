function h = fis_surface_create(ax, fis)
% Control surface of a two-input FIS drawn as gensurf(fis) draws it in a new
% axes, plus a marker for the operating point with a stem down to the floor of
% the plot box. gensurf itself replaces UI axes with a new axes, so its plotting
% is redone here, and the UI axes defaults that differ from those of a new axes
% (fonts in pixels, and NextPlot 'replacechildren', which keeps limit modes and
% the view) are set explicitly.
[X, Y, Z] = gensurf(fis);
fs = get(groot, 'DefaultAxesFontSize');
h.surface = surf(ax, X, Y, Z);
set(ax, 'FontUnits', 'points', 'FontSize', fs);
xlabel(ax, fis.Inputs(1).Name, 'Interpreter', 'none', 'FontUnits', 'points', 'FontSize', fs);
ylabel(ax, fis.Inputs(2).Name, 'Interpreter', 'none', 'FontUnits', 'points', 'FontSize', fs);
zlabel(ax, fis.Outputs(1).Name, 'Interpreter', 'none', 'FontUnits', 'points', 'FontSize', fs);
grid(ax, 'on');
view(ax, 3);
axis(ax, 'auto');
% Frozen at the gensurf limits, so the marker never rescales the plot.
axis(ax, 'manual');
h.floor = ax.ZLim(1);
h.stem = line(ax, [0 0], [0 0], [h.floor 0], 'Color', 'r', 'LineWidth', 1.5);
h.marker = line(ax, 0, 0, 0, 'LineStyle', 'none', 'Marker', 'o', 'MarkerSize', 9, ...
    'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k');
h.fis = fis;
h.range = vertcat(fis.Inputs.Range);
fis_surface_update(h, [0 0]);
end
