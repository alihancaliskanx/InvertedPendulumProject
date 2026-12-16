classdef FuzzyCascadeTest < matlab.unittest.TestCase

    methods (TestClassSetup)
        function setupPaths(~)
            add_project_paths();
        end
    end

    methods (Test)
        function meetsStepTargets(tc)
            r = run_simulation(sim_config("linear"));
            m = step_metrics(r.t, r.pos, r.pos_ref, r.fallen);
            tc.verifyFalse(m.unstable);
            tc.verifyLessThanOrEqual(m.overshoot, 10);
            tc.verifyLessThanOrEqual(m.settling_time, 7);
            tc.verifyLessThanOrEqual(m.ess, 0.01);
            tc.verifyLessThanOrEqual(max(abs(r.u_cmd)), 20);
            tc.verifyLessThanOrEqual(max(abs(r.angle)), 0.35);
        end

        function defaultRunReachesSteadyState(tc)
            r = run_simulation(sim_config("linear"));
            m = step_metrics(r.t, r.pos, r.pos_ref, r.fallen);
            tc.verifyLessThanOrEqual(m.ess, 1e-3);
        end

        function leansIntoTheStep(tc)
            % To move right the rod has to lean right first, so the cart starts
            % by moving left.
            cfg = sim_config("linear");
            r = run_simulation(cfg);
            after = r.t > cfg.reference.step_time;
            tc.verifyGreaterThan(max(r.angle(after)), 0);
            tc.verifyLessThan(min(r.pos(after)), 0);
            first = find(after & abs(r.angle) > 0.01, 1);
            tc.verifyGreaterThan(r.angle(first), 0);
        end

        function negativeStepMirrors(tc)
            cfg = sim_config("linear");
            a = run_simulation(cfg);
            cfg.reference.amplitude = -1;
            b = run_simulation(cfg);
            [tb, ib] = unique(b.t);
            tc.verifyEqual(interp1(tb, b.pos(ib), a.t), -a.pos, 'AbsTol', 1e-3);
        end

        function zeroOuterGainHoldsPosition(tc)
            cfg = sim_config("linear");
            cfg.controller.outer.h = 0;
            r = run_simulation(cfg);
            tc.verifyLessThan(max(abs(r.pos)), 1e-6);
        end

        function defaultsAreCascadeStep(tc)
            cfg = sim_config("linear");
            tc.verifyEqual(cfg.controller.name, "fuzzy_cascade");
            tc.verifyEqual(cfg.plant.x0, zeros(4, 1));
            tc.verifyEqual(cfg.reference.amplitude, 1);
        end
    end
end
