add_project_paths();
out_dir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'results', 'basic');
if ~isfolder(out_dir)
    mkdir(out_dir);
end

% Gain sets of the lecture's Fig 2.27, 2.28 and 2.29, without a force limit.
cases = [1 0.1 1; 2 0.1 1; 2 0.1 5];
fig = figure('Visible', 'off', 'Position', [100 100 1100 650]);
layout = tiledlayout(fig, 2, 3, 'TileSpacing', 'compact');
summary = table();
for k = 1:size(cases, 1)
    cfg = sim_config("linear");
    cfg.controller.name = "fuzzy_angle";
    cfg.plant.x0 = [0; 0; 0.1; 0];
    cfg.sim.t_stop = 3;
    cfg.controller.g0 = cases(k, 1);
    cfg.controller.g1 = cases(k, 2);
    cfg.controller.h = cases(k, 3);
    cfg.actuator.limit = Inf;
    r = run_simulation(cfg);

    ax = nexttile(layout, k);
    plot(ax, r.t, r.angle, 'LineWidth', 1.2);
    grid(ax, 'on');
    title(ax, sprintf('g_0 = %g, g_1 = %g, h = %g', cases(k, :)));
    ylabel(ax, 'Angle (rad)');
    ax = nexttile(layout, k + 3);
    plot(ax, r.t, r.u_cmd, 'LineWidth', 1.2);
    grid(ax, 'on');
    xlabel(ax, 'Time (s)');
    ylabel(ax, 'Input force (N)');

    summary = [summary; table(cases(k, 1), cases(k, 2), cases(k, 3), settle_time(r.t, r.angle, 0.01), ...
        max(abs(r.u_cmd)), r.pos(end), r.pos_dot(end), 'VariableNames', ...
        {'g0', 'g1', 'h', 'settling_s', 'peak_force_N', 'final_pos_m', 'final_vel_mps'})]; %#ok<AGROW>
end
exportgraphics(fig, fullfile(out_dir, 'lecture_cases.png'), 'Resolution', 150);
close(fig);
disp(summary);

cfg = sim_config("linear");
cfg.controller.name = "fuzzy_angle";
cfg.plant.x0 = [0; 0; 0.1; 0];
cfg.controller.g0 = 2;
cfg.controller.h = 5;
cfg.disturbance.pushes = [1.5 2 0.1];
cfg.sim.t_stop = 4;
r = run_simulation(cfg);

fps = 30;
tf = (0:1/fps:cfg.sim.t_stop)';
[tu, iu] = unique(r.t);
pos = interp1(tu, r.pos(iu), tf);
angle = interp1(tu, r.angle(iu), tf);
Fd = interp1(tu, r.Fd(iu), tf, 'previous');
l = cfg.plant.prm(3);

gif_file = fullfile(out_dir, 'cart_pole.gif');
fig = figure('Visible', 'off', 'Position', [100 100 720 420]);
ax = axes(fig);
for k = 1:numel(tf)
    draw_linear_pendulum(ax, pos(k), angle(k), Fd(k), l);
    set(ax, 'DataAspectRatio', [1 1 1], 'XLim', pos(k) + [-1.5 1.5], 'YLim', [-0.2 1.4]);
    xlabel(ax, 'Cart position (m)');
    label = sprintf('t = %.2f s   x = %.2f m   angle = %.3f rad', tf(k), pos(k), angle(k));
    if Fd(k) ~= 0
        label = sprintf('%s   push %g N', label, Fd(k));
    end
    title(ax, label);
    % exportgraphics cannot set the GIF frame delay, so frames are written
    % with imwrite to play back in real time.
    [frame, map] = rgb2ind(print(fig, '-RGBImage'), 256);
    if k == 1
        imwrite(frame, map, gif_file, 'gif', 'LoopCount', Inf, 'DelayTime', 1/fps);
    else
        imwrite(frame, map, gif_file, 'gif', 'WriteMode', 'append', 'DelayTime', 1/fps);
    end
end
close(fig);
fprintf('Wrote %s and %s\n', fullfile(out_dir, 'lecture_cases.png'), gif_file);

function ts = settle_time(t, angle, tol)
idx = find(abs(angle) >= tol, 1, 'last');
if isempty(idx)
    ts = t(1);
elseif idx == numel(t)
    ts = Inf;
else
    ts = t(idx + 1);
end
end
