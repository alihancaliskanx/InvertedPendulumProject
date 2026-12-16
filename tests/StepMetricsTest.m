classdef StepMetricsTest < matlab.unittest.TestCase

    properties
        t = (0:1e-3:20)'
    end

    methods (TestClassSetup)
        function setupPaths(~)
            add_project_paths();
        end
    end

    methods (Test)
        function firstOrder(tc)
            [y, r] = first_order(tc.t, 1);
            m = step_metrics(tc.t, y, r, false);
            tc.verifyFalse(m.unstable);
            tc.verifyEqual(m.overshoot, 0, 'AbsTol', 1e-6);
            tc.verifyEqual(m.rise_time, log(9), 'AbsTol', 2e-3);
            tc.verifyEqual(m.settling_time, log(50), 'AbsTol', 2e-3);
            tc.verifyEqual(m.ess, exp(-19), 'AbsTol', 1e-6);
        end

        function secondOrderOvershoot(tc)
            zeta = 0.5;
            wd = sqrt(1 - zeta^2);
            tau = max(tc.t - 1, 0);
            y = 1 - exp(-zeta*tau).*(cos(wd*tau) + zeta/wd*sin(wd*tau));
            r = double(tc.t >= 1);
            m = step_metrics(tc.t, y, r, false);
            tc.verifyEqual(m.overshoot, 100*exp(-pi*zeta/wd), 'AbsTol', 0.05);
        end

        function steadyStateError(tc)
            [y, r] = first_order(tc.t, 1);
            m = step_metrics(tc.t, 0.98*y, r, false);
            tc.verifyEqual(m.ess, 0.02, 'AbsTol', 1e-6);
        end

        function stepAtTimeZero(tc)
            [y, r] = first_order(tc.t, 0);
            m = step_metrics(tc.t, y, r, false);
            tc.verifyEqual(r(1), 1);
            tc.verifyEqual(m.rise_time, log(9), 'AbsTol', 2e-3);
        end

        function negativeStep(tc)
            [y, r] = first_order(tc.t, 1);
            pos = step_metrics(tc.t, y, r, false);
            neg = step_metrics(tc.t, -y, -r, false);
            tc.verifyEqual(neg.overshoot, pos.overshoot, 'AbsTol', 1e-9);
            tc.verifyEqual(neg.rise_time, pos.rise_time, 'AbsTol', 1e-9);
            tc.verifyEqual(neg.settling_time, pos.settling_time, 'AbsTol', 1e-9);
        end

        function sustainedOscillationNotSettled(tc)
            r = double(tc.t >= 1);
            y = r.*(1 + 0.1*sin(2*pi*(tc.t - 1)));
            m = step_metrics(tc.t, y, r, false);
            tc.verifyTrue(isnan(m.settling_time));
        end

        function zeroResponse(tc)
            r = double(tc.t >= 1);
            m = step_metrics(tc.t, zeros(size(tc.t)), r, false);
            tc.verifyTrue(all(isnan([m.overshoot m.rise_time m.settling_time])));
            tc.verifyEqual(m.ess, 1);
        end

        function wrongSideResponse(tc)
            [y, r] = first_order(tc.t, 1);
            m = step_metrics(tc.t, -0.5*y, r, false);
            tc.verifyTrue(all(isnan([m.overshoot m.rise_time m.settling_time])));
        end

        function noStepRaisesError(tc)
            z = zeros(size(tc.t));
            tc.verifyError(@() step_metrics(tc.t, z, z, false), 'pendulum:noStep');
        end

        function fallenIsUnstable(tc)
            [y, r] = first_order(tc.t, 1);
            m = step_metrics(tc.t, y, r, true);
            tc.verifyTrue(m.unstable);
            tc.verifyTrue(all(isnan([m.overshoot m.rise_time m.settling_time m.ess])));
        end
    end
end

function [y, r] = first_order(t, t_step)
r = double(t >= t_step);
y = r.*(1 - exp(-(t - t_step)));
end
