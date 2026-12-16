function T = lut_resolution_study(out_dir, sizes)
% Runs lut_cascade with each grid size and compares it with fuzzy_cascade on
% the default step. Writes the table and a figure of the position difference.
if ~isfolder(out_dir)
    mkdir(out_dir);
end
cfg = sim_config("linear");
f = run_simulation(cfg);
cfg.controller.name = "lut_cascade";
n = numel(sizes);
T = table('Size', [n 6], 'VariableTypes', repmat("double", 1, 6), 'VariableNames', ...
    ["Points" "MaxPosDiff_m" "MaxForceDiff_N" "Overshoot_pct" "SettlingTime_s" "Ess_m"]);
fig = report_figure();
ax = axes(fig);
hold(ax, 'on');
for k = 1:n
    cfg.controller.lut_points = sizes(k);
    l = run_simulation(cfg);
    [tl, i] = unique(l.t);
    dpos = interp1(tl, l.pos(i), f.t) - f.pos;
    du = interp1(tl, l.u_cmd(i), f.t) - f.u_cmd;
    m = step_metrics(l.t, l.pos, l.pos_ref, l.fallen);
    T(k, :) = {sizes(k), max(abs(dpos)), max(abs(du)), m.overshoot, m.settling_time, m.ess};
    plot(ax, f.t, dpos, 'DisplayName', sprintf('%d x %d grid', sizes(k), sizes(k)));
end
xlabel(ax, 'Time (s)');
ylabel(ax, 'Position difference, LUT - FLC (m)');
legend(ax, 'Location', 'best');
grid(ax, 'on');
writetable(T, fullfile(out_dir, 'lut_resolution.csv'));
exportgraphics(fig, fullfile(out_dir, 'lut_resolution.png'));
close(fig);
end
