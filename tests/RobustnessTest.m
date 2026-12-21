classdef RobustnessTest < matlab.unittest.TestCase

    methods (TestClassSetup)
        function setupPaths(~)
            add_project_paths();
        end
    end

    methods (Test)
        function fallenScenarioReported(tc)
            cfg = sim_config("linear");
            scen = struct('name', "l +20 %", 'scale', [1 1 1.2], 'pushes', zeros(0, 3), 't_stop', cfg.sim.t_stop);
            T = robustness_study(cfg, "pid_cascade", scen);
            tc.verifyTrue(T.Unstable);
            tc.verifyTrue(all(isnan([T.Overshoot_pct T.RiseTime_s T.SettlingTime_s ...
                T.Ess_m T.MaxDeviation_m T.RecoveryTime_s])));
        end

        function pushScenarioMeasured(tc)
            cfg = sim_config("linear");
            scen = struct('name', "2 N, 0.2 s", 'scale', [1 1 1], 'pushes', [10 2 0.2], 't_stop', 40);
            T = robustness_study(cfg, "fuzzy_cascade", scen);
            tc.verifyFalse(T.Unstable);
            tc.verifyGreaterThan(T.MaxDeviation_m, 1.6);
            tc.verifyLessThan(T.MaxDeviation_m, 1.9);
            tc.verifyTrue(isfinite(T.RecoveryTime_s));
            tc.verifyLessThan(T.RecoveryTime_s, 20);
        end

        function scenariosDoNotLeak(tc)
            cfg = sim_config("linear");
            scens = struct( ...
                'name', {"l +20 %", "Nominal"}, ...
                'scale', {[1 1 1.2], [1 1 1]}, ...
                'pushes', {zeros(0, 3), zeros(0, 3)}, ...
                't_stop', {cfg.sim.t_stop, cfg.sim.t_stop});
            T = robustness_study(cfg, "fuzzy_cascade", scens);
            ref = compare_controllers(cfg, "fuzzy_cascade");
            nom = T(T.Scenario == "Nominal", :);
            tc.verifyEqual(nom.SettlingTime_s, ref.SettlingTime_s, 'AbsTol', 1e-9);
        end
    end
end
