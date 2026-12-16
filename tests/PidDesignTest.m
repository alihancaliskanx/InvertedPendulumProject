classdef PidDesignTest < matlab.unittest.TestCase

    properties
        prm
        pid
    end

    methods (TestClassSetup)
        function design(tc)
            add_project_paths();
            cfg = sim_config("linear");
            tc.prm = cfg.plant.prm;
            tc.pid = pid_start_gains(tc.prm, 100, [15 0.8]);
        end
    end

    methods (Test)
        function gainsAreNonNegative(tc)
            for loop = ["inner" "outer"]
                g = tc.pid.(loop);
                tc.verifyGreaterThan(g.kp, 0);
                tc.verifyGreaterThan(g.kd, 0);
                tc.verifyGreaterThanOrEqual(g.ki, 0);
            end
        end

        function closedLoopIsStable(tc)
            sys = pid_cascade_linear(tc.prm, 100, tc.pid);
            tc.verifyTrue(all(real(pole(sys)) < 0));
        end

        function unitDcGainToPosition(tc)
            sys = pid_cascade_linear(tc.prm, 100, tc.pid);
            tc.verifyEqual(dcgain(sys(1, 1)), 1, 'AbsTol', 1e-6);
        end
    end
end
