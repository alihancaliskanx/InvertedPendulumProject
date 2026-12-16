function [T, runs] = compare_controllers(cfg, names)
% Runs each controller on the same experiment and measures its position step.
n = numel(names);
T = table('Size', [n 8], 'VariableTypes', ["string" "logical" repmat("double", 1, 6)], 'VariableNames', ...
    ["Controller" "Unstable" "Overshoot_pct" "RiseTime_s" "SettlingTime_s" "Ess_m" "MaxForce_N" "MaxAngle_rad"]);
for k = 1:n
    cfg.controller.name = names(k);
    r = run_simulation(cfg);
    m = step_metrics(r.t, r.pos, r.pos_ref, r.fallen);
    T(k, :) = {names(k), m.unstable, m.overshoot, m.rise_time, m.settling_time, m.ess, ...
        max(abs(r.u_cmd)), max(abs(r.angle))};
    runs(k) = r; %#ok<AGROW>
end
end
