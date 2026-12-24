function h = fis_mf_plot(axs, fis)
% Membership functions of input 1, input 2 and output 1 of a FIS in axs(1:3),
% drawn as plotmf draws them in a new axes, plus a vertical marker line on each
% input axes. plotmf itself always draws into the current axes, which UI axes
% never are. The fonts and box of a new axes are set explicitly, because UI axes
% default to other values.
fs = get(groot, 'DefaultAxesFontSize');
types = ["input" "input" "output"];
idx = [1 2 1];
names = [fis.Inputs(1).Name fis.Inputs(2).Name fis.Outputs(1).Name];
for k = 1:3
    ax = axs(k);
    [x, y] = plotmf(fis, types(k), idx(k));
    plot(ax, x, y);
    set(ax, 'FontUnits', 'points', 'FontSize', fs, 'Box', 'on');
    x = x(:, 1)';
    axis(ax, [x(1) x(end) -0.1 1.1]);
    xlabel(ax, names(k), 'FontUnits', 'points', 'FontSize', fs, 'Interpreter', 'none');
    ylabel(ax, 'Degree of membership', 'FontUnits', 'points', 'FontSize', fs, 'Interpreter', 'none');
    span = abs(x(end) - x(1));
    mfs = fis.(types(k) + "s")(idx(k)).MembershipFunctions;
    for i = 1:numel(mfs)
        peak = abs(y(:, i) - max(y(:, i))) < 1e-3;
        label = text(ax, mean(x(peak)), 1.05, mfs(i).Name, 'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'middle', 'FontUnits', 'points', 'FontSize', fs, 'Interpreter', 'none');
        ext = label.Extent;
        if ext(1) < x(1)
            set(label, 'HorizontalAlignment', 'left', 'Position', [x(1) + 0.01*span, 1.05]);
        elseif ext(1) + ext(3) > x(end)
            set(label, 'HorizontalAlignment', 'right', 'Position', [x(end) - 0.01*span, 1.05]);
        end
    end
end
for k = 1:2
    h.marker(k) = line(axs(k), [0 0], [0 1], 'Color', 'r', 'LineWidth', 1.5);
end
h.range = vertcat(fis.Inputs(1:2).Range);
fis_mf_update(h, [0 0]);
end
