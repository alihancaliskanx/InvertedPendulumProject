function T = export_comparison(out_dir)
% Runs the uncontrolled system and the three cascades on the default 1 m step
% and writes the comparison table and its figures to out_dir.
if ~isfolder(out_dir)
    mkdir(out_dir);
end
names = ["open_loop" "pid_cascade" "fuzzy_cascade" "lut_cascade"];
labels = ["Uncontrolled" "PID" "FLC" "LUT"];
cfg = sim_config("linear");
[T, runs] = compare_controllers(cfg, names);
writetable(T, fullfile(out_dir, 'comparison.csv'));

rows = strings(numel(names), 1);
for k = 1:numel(names)
    if T.Unstable(k)
        values = "-- & -- & -- & --";
    else
        values = sprintf('%.2f & %.2f & %.2f & %.1e', T.Overshoot_pct(k), T.RiseTime_s(k), ...
            T.SettlingTime_s(k), T.Ess_m(k));
    end
    rows(k) = labels(k) + " & " + values + " \\";
end
writelines(rows, fullfile(out_dir, 'comparison.tex'));

% SeriesIndex keeps each controller in the same color in every figure.
cascades = 2:numel(names);
fig = report_figure();
ax = axes(fig);
hold(ax, 'on');
plot(ax, runs(2).t, runs(2).pos_ref, 'k--', 'DisplayName', 'Reference');
for k = cascades
    plot(ax, runs(k).t, runs(k).pos, 'SeriesIndex', k - 1, 'DisplayName', labels(k));
end
xlabel(ax, 'Time (s)');
ylabel(ax, 'Cart position (m)');
legend(ax, 'Location', 'southeast');
grid(ax, 'on');
save_figure(fig, fullfile(out_dir, 'step_response.png'));

fig = report_figure();
tiles = tiledlayout(fig, 2, 1);
angle_ax = nexttile(tiles);
force_ax = nexttile(tiles);
hold([angle_ax force_ax], 'on');
for k = cascades
    plot(angle_ax, runs(k).t, runs(k).angle, 'SeriesIndex', k - 1, 'DisplayName', labels(k));
    plot(force_ax, runs(k).t, runs(k).u_act, 'SeriesIndex', k - 1, 'DisplayName', labels(k));
end
ylabel(angle_ax, 'Rod angle (rad)');
ylabel(force_ax, 'Force on cart (N)');
xlabel(force_ax, 'Time (s)');
legend(angle_ax, 'Location', 'northeast');
legend(force_ax, 'Location', 'northeast');
grid([angle_ax force_ax], 'on');
save_figure(fig, fullfile(out_dir, 'angle_force.png'));

r = runs(1);
fig = report_figure();
tiles = tiledlayout(fig, 2, 1);
pos_ax = nexttile(tiles);
plot(pos_ax, r.t, r.pos, 'DisplayName', 'Cart position');
xline(pos_ax, cfg.reference.step_time, '--', sprintf('%g N force step', cfg.reference.amplitude), ...
    'HandleVisibility', 'off');
ylabel(pos_ax, 'Cart position (m)');
angle_ax = nexttile(tiles);
plot(angle_ax, r.t, r.angle, 'DisplayName', 'Rod angle');
ylabel(angle_ax, 'Rod angle (rad)');
xlabel(angle_ax, 'Time (s)');
legend(pos_ax, 'Location', 'best');
legend(angle_ax, 'Location', 'best');
grid([pos_ax angle_ax], 'on');
save_figure(fig, fullfile(out_dir, 'open_loop.png'));
end

function save_figure(fig, file)
exportgraphics(fig, file);
close(fig);
end
