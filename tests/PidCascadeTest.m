classdef PidCascadeTest < matlab.unittest.TestCase

    methods (TestClassSetup)
        function setupPaths(~)
            add_project_paths();
        end
    end

    methods (Test)
        function smallStepMatchesLinearDesign(tc)
            cfg = pid_cfg();
            cfg.reference.amplitude = 0.01;
            verify_matches_linear(tc, cfg);
        end

        function outerIntegralMatchesLinearDesign(tc)
            cfg = pid_cfg();
            cfg.reference.amplitude = 0.01;
            cfg.controller.pid.outer.ki = 0.02;
            [t, with_ki] = linear_response(cfg);
            cfg_pd = cfg;
            cfg_pd.controller.pid.outer.ki = 0;
            [~, without_ki] = linear_response(cfg_pd);
            % The integral path has to change the response well beyond the
            % tolerance, or a broken path would go unnoticed.
            tc.assertGreaterThan(max(abs(with_ki(:, 1) - without_ki(:, 1))), 10*2e-4);
            verify_matches_linear(tc, cfg);
        end

        function meetsStepTargets(tc)
            r = run_simulation(pid_cfg());
            m = step_metrics(r.t, r.pos, r.pos_ref, r.fallen);
            tc.verifyFalse(m.unstable);
            tc.verifyLessThanOrEqual(m.overshoot, 10);
            tc.verifyLessThanOrEqual(m.settling_time, 7);
            tc.verifyLessThanOrEqual(m.ess, 0.01);
            tc.verifyLessThanOrEqual(max(abs(r.u_cmd)), 20);
            tc.verifyLessThanOrEqual(max(abs(r.angle)), 0.35);
        end

        function leansIntoTheStep(tc)
            cfg = pid_cfg();
            r = run_simulation(cfg);
            after = r.t > cfg.reference.step_time;
            tc.verifyGreaterThan(max(r.angle(after)), 0);
            tc.verifyLessThan(min(r.pos(after)), 0);
            first = find(after & abs(r.angle) > 0.01, 1);
            tc.verifyGreaterThan(r.angle(first), 0);
        end

        function negativeStepMirrors(tc)
            cfg = pid_cfg();
            a = run_simulation(cfg);
            cfg.reference.amplitude = -1;
            b = run_simulation(cfg);
            [tb, ib] = unique(b.t);
            tc.verifyEqual(interp1(tb, b.pos(ib), a.t), -a.pos, 'AbsTol', 1e-3);
        end

        function refLimitHoldsOnLargeStep(tc)
            for ki = [0 0.02]
                cfg = pid_cfg();
                cfg.reference.amplitude = 3;
                cfg.controller.pid.outer.ki = ki;
                r = run_simulation(cfg);
                limit = cfg.controller.outer.ref_limit;
                label = sprintf('outer ki %g', ki);
                tc.verifyGreaterThanOrEqual(max(abs(r.ref)), limit - 1e-6, label);
                tc.verifyFalse(r.fallen, label);
                tc.verifyLessThanOrEqual(max(abs(r.ref)), limit + 1e-9, label);
            end
        end

        function zeroOuterGainHoldsPosition(tc)
            cfg = pid_cfg();
            cfg.controller.pid.outer = struct('kp', 0, 'ki', 0, 'kd', 0);
            r = run_simulation(cfg);
            tc.verifyLessThan(max(abs(r.pos)), 1e-6);
        end

        function unknownPidFieldRejected(tc)
            cfg = pid_cfg();
            cfg.controller.pid.inner.Kp = 1;
            try
                run_simulation(cfg);
                tc.verifyFail('No error was raised.');
            catch err
                tc.verifyEqual(err.identifier, 'pendulum:unknownField');
                tc.verifySubstring(err.message, 'controller.pid.inner.Kp');
            end
        end
    end
end

function cfg = pid_cfg()
cfg = sim_config("linear");
cfg.controller.name = "pid_cascade";
end

function [t, y] = linear_response(cfg)
t = (0:1e-3:cfg.sim.t_stop)';
u = cfg.reference.amplitude*(t >= cfg.reference.step_time);
y = lsim(pid_cascade_linear(cfg.plant.prm, cfg.actuator.pole, cfg.controller.pid), u, t, 'zoh');
end

function verify_matches_linear(tc, cfg)
r = run_simulation(cfg);
[t, y] = linear_response(cfg);
[tr, k] = unique(r.t);
tc.verifyLessThanOrEqual(max(abs(interp1(tr, r.pos(k), t) - y(:, 1))), 2e-4);
tc.verifyLessThanOrEqual(max(abs(interp1(tr, r.angle(k), t) - y(:, 2))), 2e-4);
end
