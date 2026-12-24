classdef FisEvaluatorTest < matlab.unittest.TestCase

    methods (TestClassSetup)
        function setupPaths(~)
            add_project_paths();
        end
    end

    methods (Test)
        function matchesEvalfis(tc)
            % A grid through the set breakpoints and past both ends of the
            % input ranges. The largest difference measured on it is 5e-14
            % (force, in N) for the angle FIS.
            opt = evalfisOptions('OutOfRangeInputValueMessage', 'none');
            for file = ["linear_angle.fis" "linear_position.fis"]
                fis = readfis(file);
                r = 1.2*vertcat(fis.Inputs.Range);
                [i, j] = ndgrid(linspace(r(1, 1), r(1, 2), 121), linspace(r(2, 1), r(2, 2), 121));
                X = [i(:) j(:)];
                f = fis_evaluator(fis);
                got = zeros(size(X, 1), 1);
                for k = 1:size(X, 1)
                    got(k) = f(X(k, :));
                end
                tc.verifyEqual(got, evalfis(fis, X, opt), 'AbsTol', 1e-12, file);
            end
        end

        function otherFisLeftToEvalfis(tc)
            fis = readfis("linear_angle.fis");
            fis.AggregationMethod = "max";
            f = fis_evaluator(fis);
            x = [0.3 -0.2];
            tc.verifyEqual(f(x), evalfis(fis, x));
        end
    end
end
