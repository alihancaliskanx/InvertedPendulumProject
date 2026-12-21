function [T, runs] = robustness_study(cfg, names, scenarios)
% Runs compare_controllers over each robustness scenario and appends push metrics.
n_scen = numel(scenarios);
tables = cell(n_scen, 1);
runs = cell(n_scen, 1);

for s = 1:n_scen
    sc = cfg;
    sc.plant.prm(1:3) = cfg.plant.prm(1:3).*scenarios(s).scale(:);
    sc.disturbance.pushes = scenarios(s).pushes;
    sc.sim.t_stop = scenarios(s).t_stop;

    [Ts, scen_runs] = compare_controllers(sc, names);
    n = height(Ts);
    max_dev = nan(n, 1);
    rec_time = nan(n, 1);

    if ~isempty(scenarios(s).pushes)
        t_push = scenarios(s).pushes(1, 1);
        for k = 1:n
            if ~scen_runs(k).fallen
                pm = push_metrics(scen_runs(k).t, scen_runs(k).pos, scen_runs(k).pos_ref, t_push);
                max_dev(k) = pm.max_deviation;
                rec_time(k) = pm.recovery_time;
            end
        end
    end

    Ts = addvars(Ts, repmat(string(scenarios(s).name), n, 1), 'Before', 1, 'NewVariableNames', "Scenario");
    Ts.MaxDeviation_m = max_dev;
    Ts.RecoveryTime_s = rec_time;
    tables{s} = Ts;
    runs{s} = scen_runs;
end

T = vertcat(tables{:});
end
