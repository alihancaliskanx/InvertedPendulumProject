classdef PositionFisTest < matlab.unittest.TestCase

    properties
        fis
        grid
    end

    methods (TestClassSetup)
        function setupFis(tc)
            add_project_paths();
            tc.fis = build_position_fis();
            [E, D] = meshgrid(linspace(-1, 1, 9));
            tc.grid = [E(:) D(:)];
        end
    end

    methods (Test)
        function inferenceSettings(tc)
            tc.verifyEqual(string(tc.fis.AndMethod), "min");
            tc.verifyEqual(string(tc.fis.ImplicationMethod), "min");
            tc.verifyEqual(string(tc.fis.AggregationMethod), "sum");
            tc.verifyEqual(string(tc.fis.DefuzzificationMethod), "centroid");
            tc.verifyNumElements(tc.fis.Rules, 25);
            tc.verifyNumElements(tc.fis.Inputs, 2);
            tc.verifyNumElements(tc.fis.Outputs, 1);
        end

        function zeroAtOrigin(tc)
            tc.verifyEqual(evalfis(tc.fis, [0 0]), 0, 'AbsTol', 1e-9);
        end

        function oddSymmetry(tc)
            tc.verifyEqual(evalfis(tc.fis, -tc.grid), -evalfis(tc.fis, tc.grid), 'AbsTol', 1e-9);
        end

        function targetRightLeansRight(tc)
            tc.verifyGreaterThan(evalfis(tc.fis, [0.5 0]), 0);
            tc.verifyGreaterThan(evalfis(tc.fis, [0 0.5]), 0);
        end

        function smallErrorOutput(tc)
            % zero fires at 0.8 and possmall at 0.2; min implication clips them to
            % areas 0.48 and 0.18, so the centroid is 0.18*0.5/0.66.
            tc.verifyEqual(evalfis(tc.fis, [0.1 0]), 0.09/0.66, 'AbsTol', 0.005);
        end

        function scaffoldWritesFile(tc)
            f = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'fis', 'linear_position.fis');
            tc.assertTrue(isfile(f));
            tc.verifyEqual(evalfis(readfis(f), tc.grid), evalfis(tc.fis, tc.grid), 'AbsTol', 1e-9);
        end
    end
end
