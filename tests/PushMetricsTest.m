classdef PushMetricsTest < matlab.unittest.TestCase

    methods (TestClassSetup)
        function setupPaths(~)
            add_project_paths();
        end
    end

    methods (Test)
        function deviationAndRecovery(tc)
            t = (0:0.01:40)';
            r = double(t >= 1);
            y = r;
            k = t >= 10;
            tau = t(k) - 10;
            % Exponential decay from 0.5 crosses 0.02 at tau = ln(25) / 0.8 = 4.0236 s.
            y(k) = r(k) + 0.5*exp(-0.8*tau);

            m = push_metrics(t, y, r, 10);
            tc.verifyEqual(m.max_deviation, 0.5, 'AbsTol', 1e-9);
            tc.verifyEqual(m.recovery_time, log(25)/0.8, 'AbsTol', 0.02);
        end

        function noRecoveryIsNaN(tc)
            t = (0:0.01:40)';
            r = double(t >= 1);
            y = r + 0.1*double(t >= 10);

            m = push_metrics(t, y, r, 10);
            tc.verifyEqual(m.max_deviation, 0.1, 'AbsTol', 1e-9);
            tc.verifyTrue(isnan(m.recovery_time));
        end

        function ignoresStepBeforePush(tc)
            t = (0:0.01:40)';
            r = double(t >= 1);
            y = r + 0.3*double(t >= 2 & t <= 3);

            m = push_metrics(t, y, r, 10);
            tc.verifyLessThan(m.max_deviation, 0.3);
            tc.verifyEqual(m.recovery_time, 0, 'AbsTol', 1e-9);
        end
    end
end
