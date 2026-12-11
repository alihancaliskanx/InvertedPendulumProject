classdef Lecture9FisTest < matlab.unittest.TestCase

    properties
        fis
        opt
    end

    methods (TestClassSetup)
        function setupFis(tc)
            add_project_paths();
            tc.fis = build_lecture9_fis();
            tc.opt = evalfisOptions('OutOfRangeInputValueMessage', 'none');
        end
    end

    methods (Test)
        function lectureMethods(tc)
            tc.verifyEqual(string(tc.fis.AndMethod), "min");
            tc.verifyEqual(string(tc.fis.ImplicationMethod), "min");
            % The lecture's center of gravity weights each implied set by its own
            % area, which is sum aggregation followed by centroid.
            tc.verifyEqual(string(tc.fis.AggregationMethod), "sum");
            tc.verifyEqual(string(tc.fis.DefuzzificationMethod), "centroid");
            tc.verifyNumElements(tc.fis.Rules, 25);
        end

        function workedExample(tc)
            % Lecture 9: e = 0, de = pi/8 - pi/32 gives u = -6.81 N
            tc.verifyEqual(evalfis(tc.fis, [0, pi/8 - pi/32], tc.opt), -6.81, 'AbsTol', 0.15);
        end

        function ruleTableAtSetPeaks(tc)
            ePk = [-pi/2 -pi/4 0 pi/4 pi/2];
            dPk = [-pi/4 -pi/8 0 pi/8 pi/4];
            T = [2 2 2 1 0; 2 2 1 0 -1; 2 1 0 -1 -2; 1 0 -1 -2 -2; 0 -1 -2 -2 -2];
            for i = 1:5
                for j = 1:5
                    tc.verifyEqual(evalfis(tc.fis, [ePk(i) dPk(j)], tc.opt), 10*T(i, j), 'AbsTol', 0.2);
                end
            end
        end

        function oddSymmetry(tc)
            pts = [0.1 0.05; -0.3 0.2; 0.7 -0.6; 1.2 0.9];
            for k = 1:size(pts, 1)
                tc.verifyEqual(evalfis(tc.fis, pts(k, :), tc.opt), -evalfis(tc.fis, -pts(k, :), tc.opt), 'AbsTol', 1e-9);
            end
        end

        function saturatesBeyondRange(tc)
            tc.verifyEqual(evalfis(tc.fis, [-2, 0], tc.opt), evalfis(tc.fis, [-pi/2, 0], tc.opt), 'AbsTol', 1e-9);
            tc.verifyEqual(evalfis(tc.fis, [0, 3], tc.opt), evalfis(tc.fis, [0, pi/4], tc.opt), 'AbsTol', 1e-9);
        end
    end
end
