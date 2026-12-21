function [P, D] = export_robustness(out_dir)
% Runs parameter-variation and tip-push robustness studies and writes tables and figures.
if ~isfolder(out_dir)
    mkdir(out_dir);
end

cfg = sim_config("linear");
names = ["pid_cascade" "fuzzy_cascade" "lut_cascade"];
labels = ["PID" "FLC" "LUT"];
no_push = zeros(0, 3);

param_scenarios = struct( ...
    'name', {"Nominal", "M -20 %", "M +20 %", "m -20 %", "m +20 %", "l -20 %", "l +20 %"}, ...
    'scale', {[1 1 1], [0.8 1 1], [1.2 1 1], [1 0.8 1], [1 1.2 1], [1 1 0.8], [1 1 1.2]}, ...
    'pushes', {no_push, no_push, no_push, no_push, no_push, no_push, no_push}, ...
    't_stop', {cfg.sim.t_stop, cfg.sim.t_stop, cfg.sim.t_stop, cfg.sim.t_stop, cfg.sim.t_stop, cfg.sim.t_stop, cfg.sim.t_stop});

push_scenarios = struct( ...
    'name', {"1 N, 0.2 s", "2 N, 0.2 s"}, ...
    'scale', {[1 1 1], [1 1 1]}, ...
    'pushes', {[10 1 0.2], [10 2 0.2]}, ...
    't_stop', {40, 40});

P = robustness_study(cfg, names, param_scenarios);
[D, push_runs] = robustness_study(cfg, names, push_scenarios);

writetable(P, fullfile(out_dir, 'robustness_params.csv'));
writetable(D, fullfile(out_dir, 'robustness_push.csv'));

write_param_tex(P, param_scenarios, names, fullfile(out_dir, 'robustness_params.tex'));
write_push_tex(D, push_scenarios, names, fullfile(out_dir, 'robustness_push.tex'));

plot_push_response(push_runs{2}, labels, fullfile(out_dir, 'push_response.png'));
end

function write_param_tex(P, scenarios, names, file)
rows = strings(numel(scenarios), 1);
for s = 1:numel(scenarios)
    sname = string(scenarios(s).name);
    parts = strings(1, numel(names));
    for k = 1:numel(names)
        row = P(P.Scenario == sname & P.Controller == names(k), :);
        if row.Unstable
            parts(k) = "\multicolumn{2}{c}{fell}";
        else
            parts(k) = sprintf('%s & %s', fmt_num(row.Overshoot_pct), fmt_num(row.SettlingTime_s));
        end
    end
    rows(s) = escape_tex(sname) + " & " + strjoin(parts, " & ") + " \\";
end
writelines(rows, file);
end

function write_push_tex(D, scenarios, names, file)
rows = strings(numel(scenarios), 1);
for s = 1:numel(scenarios)
    sname = string(scenarios(s).name);
    parts = strings(1, numel(names));
    for k = 1:numel(names)
        row = D(D.Scenario == sname & D.Controller == names(k), :);
        if row.Unstable
            parts(k) = "\multicolumn{2}{c}{fell}";
        else
            parts(k) = sprintf('%s & %s', fmt_num(row.MaxDeviation_m), fmt_num(row.RecoveryTime_s));
        end
    end
    rows(s) = escape_tex(sname) + " & " + strjoin(parts, " & ") + " \\";
end
writelines(rows, file);
end

function plot_push_response(runs, labels, file)
fig = report_figure();
ax = axes(fig);
hold(ax, 'on');
mask_ref = runs(1).t >= 8;
plot(ax, runs(1).t(mask_ref), runs(1).pos_ref(mask_ref), 'k--', 'DisplayName', 'Reference');
for k = 1:numel(runs)
    mask = runs(k).t >= 8;
    plot(ax, runs(k).t(mask), runs(k).pos(mask), 'SeriesIndex', k, 'DisplayName', labels(k));
end
xline(ax, 10, ':', '2 N push (0.2 s)', 'HandleVisibility', 'off');
xlabel(ax, 'Time (s)');
ylabel(ax, 'Cart position (m)');
legend(ax, 'Location', 'southeast');
grid(ax, 'on');
exportgraphics(fig, file);
close(fig);
end

function s = fmt_num(v)
if isnan(v)
    s = "--";
else
    s = sprintf('%.2f', v);
end
end

function s = escape_tex(s)
s = replace(s, "%", "\%");
end
