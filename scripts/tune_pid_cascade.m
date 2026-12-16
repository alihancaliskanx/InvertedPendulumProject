% Gain search for pid_cascade. pidtune on the linearized model gives the inner
% loop and the starting outer gains. A grid over the outer gains is screened on
% the linear model, as in Ogata's computational approach, and the best linear
% candidates are checked on the nonlinear model against the step targets.
root = fileparts(fileparts(mfilename('fullpath')));
out_dir = fullfile(root, 'results', 'tuning');
if ~isfolder(out_dir)
    mkdir(out_dir);
end
cfg = sim_config("linear");
cfg.controller.name = "pid_cascade";
prm = cfg.plant.prm;
start = pid_start_gains(prm, cfg.actuator.pole, [15 0.8]);
fprintf('pidtune inner: kp %.4g ki %.4g kd %.4g\n', start.inner.kp, start.inner.ki, start.inner.kd);
fprintf('pidtune outer: kp %.4g ki %.4g kd %.4g\n', start.outer.kp, start.outer.ki, start.outer.kd);

% Force to position holds two integrators, so a step needs no outer integral
% action for zero steady-state error; the pidtune integral gain only adds a
% slow tail to the response.
[kp, kd] = ndgrid(0.02:0.01:0.15, 0.04:0.01:0.20);
t = (0:1e-3:cfg.sim.t_stop - cfg.reference.step_time)';
lin = table('Size', [numel(kp) 6], 'VariableTypes', repmat("double", 1, 6), ...
    'VariableNames', ["kp" "kd" "Overshoot_pct" "SettlingTime_s" "MaxForce_N" "MaxAngle_rad"]);
for k = 1:numel(kp)
    g = start;
    g.outer = struct('kp', kp(k), 'ki', 0, 'kd', kd(k));
    y = step(pid_cascade_linear(prm, cfg.actuator.pole, g), t);
    m = step_metrics(t, y(:, 1), ones(size(t)), false);
    lin(k, :) = {kp(k), kd(k), m.overshoot, m.settling_time, max(abs(y(:, 3))), max(abs(y(:, 2)))};
end
writetable(lin, fullfile(out_dir, 'pid_linear_search.csv'));

ok = lin.Overshoot_pct <= 10 & lin.SettlingTime_s <= 7 & lin.MaxForce_N <= 20 & lin.MaxAngle_rad <= 0.35;
cand = sortrows(lin(ok, :), 'SettlingTime_s');
cand = cand(1:min(10, height(cand)), ["kp" "kd"]);
res = table('Size', [height(cand) 7], 'VariableTypes', repmat("double", 1, 7), ...
    'VariableNames', ["Overshoot_pct" "RiseTime_s" "SettlingTime_s" "Ess_m" "MaxForce_N" "MaxAngle_rad" "Fallen"]);
for k = 1:height(cand)
    cfg.controller.pid = struct('inner', start.inner, 'outer', struct('kp', cand.kp(k), 'ki', 0, 'kd', cand.kd(k)));
    r = run_simulation(cfg);
    m = step_metrics(r.t, r.pos, r.pos_ref, r.fallen);
    res(k, :) = {m.overshoot, m.rise_time, m.settling_time, m.ess, max(abs(r.u_cmd)), max(abs(r.angle)), r.fallen};
end
search = [cand res];
writetable(search, fullfile(out_dir, 'pid_search.csv'));
disp(search);

meets = ~search.Fallen & search.Overshoot_pct <= 10 & search.SettlingTime_s <= 7 & search.Ess_m <= 0.01 & ...
    search.MaxForce_N <= 20 & search.MaxAngle_rad <= 0.35;
if ~any(meets)
    disp('No candidate meets every target on the nonlinear model.');
else
    winners = search(meets, :);
    % Settling times within 0.2 s count as a tie, broken by the smaller force.
    close_enough = winners(winners.SettlingTime_s <= min(winners.SettlingTime_s) + 0.2, :);
    [~, k] = min(close_enough.MaxForce_N);
    disp('Selected:');
    disp(close_enough(k, :));
end
