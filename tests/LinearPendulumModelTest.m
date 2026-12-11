classdef LinearPendulumModelTest < matlab.unittest.TestCase

    properties
        prm
    end

    methods (TestClassSetup)
        function setupPaths(tc)
            add_project_paths();
            p = linear_pendulum_params();
            tc.prm = [p.M; p.m; p.l; p.g];
        end
    end

    methods (Test)
        function satisfiesEquationsOfMotion(tc)
            M = tc.prm(1); m = tc.prm(2); l = tc.prm(3); g = tc.prm(4);
            cases = {zeros(4, 1), 0, 0; [0.3; -1; 0.4; 2], 5, 0; [-0.2; 0.5; -1.1; -3], -12, 3};
            for k = 1:size(cases, 1)
                [s, F, Fd] = cases{k, :};
                d = linear_pendulum_dynamics(s, F, Fd, tc.prm);
                th = s(3); w = s(4); xdd = d(2); thdd = d(4);
                tc.verifyEqual(d([1 3]), s([2 4]), 'AbsTol', 1e-12);
                tc.verifyEqual((M+m)*xdd + m*l*cos(th)*thdd - m*l*sin(th)*w^2, F + Fd, 'AbsTol', 1e-9);
                tc.verifyEqual(m*l*cos(th)*xdd + 4/3*m*l^2*thdd - m*g*l*sin(th), 2*l*Fd*cos(th), 'AbsTol', 1e-9);
            end
        end

        function conservesEnergyUnforced(tc)
            f = @(t, s) linear_pendulum_dynamics(s, 0, 0, tc.prm);
            [~, S] = ode45(f, [0 1], [0; 0; 0.3; 0], odeset('RelTol', 1e-10, 'AbsTol', 1e-12));
            E = arrayfun(@(k) linear_pendulum_energy(S(k, :)', tc.prm), 1:size(S, 1));
            tc.verifyLessThan(max(abs(E - E(1))), 1e-6 * abs(E(1)));
        end

        function linearizationMatchesFiniteDifference(tc)
            [A, B] = linear_pendulum_linearization(tc.prm);
            f = @(s, F) linear_pendulum_dynamics(s, F, 0, tc.prm);
            d = 1e-6;
            An = zeros(4);
            for j = 1:4
                e = zeros(4, 1);
                e(j) = d;
                An(:, j) = (f(e, 0) - f(-e, 0)) / (2*d);
            end
            tc.verifyEqual(A, An, 'AbsTol', 1e-5);
            tc.verifyEqual(B, (f(zeros(4, 1), d) - f(zeros(4, 1), -d)) / (2*d), 'AbsTol', 1e-5);
        end

        function forceSignConvention(tc)
            d = linear_pendulum_dynamics(zeros(4, 1), 1, 0, tc.prm);
            tc.verifyGreaterThan(d(2), 0);
            tc.verifyLessThan(d(4), 0);
        end

        function tipPushSignConvention(tc)
            d = linear_pendulum_dynamics(zeros(4, 1), 0, 1, tc.prm);
            tc.verifyGreaterThan(d(4), 0);
        end

        function pathsIndependentOfCurrentFolder(tc)
            tc.applyFixture(matlab.unittest.fixtures.WorkingFolderFixture);
            add_project_paths();
            tc.verifyNotEmpty(which('linear_pendulum_dynamics'));
        end
    end
end
