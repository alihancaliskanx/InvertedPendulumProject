classdef ResultsExportTest < matlab.unittest.TestCase

    methods (TestClassSetup)
        function setupPaths(~)
            add_project_paths();
        end
    end

    methods (Test)
        function exportCreatesFolder(tc)
            root = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            folder = fullfile(root, 'comparison');
            T = export_comparison(folder);
            for file = ["comparison.csv" "comparison.tex" "step_response.png" "angle_force.png" "open_loop.png"]
                tc.verifyTrue(isfile(fullfile(folder, file)), file);
            end
            uncontrolled = T(T.Controller == "open_loop", :);
            tc.verifyTrue(uncontrolled.Unstable);
            tc.verifyTrue(all(isnan([uncontrolled.Overshoot_pct uncontrolled.RiseTime_s ...
                uncontrolled.SettlingTime_s uncontrolled.Ess_m])));
            tc.verifyFalse(any(T.Unstable(T.Controller ~= "open_loop")));
            lines = strtrim(readlines(fullfile(folder, 'comparison.tex')));
            tc.verifyEqual(nnz(endsWith(lines, "\\")), 4);
            verify_light_background(tc, fullfile(folder, 'step_response.png'));
        end

        function fisFiguresWritten(tc)
            folder = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            export_fis_figures(folder);
            cfg = sim_config("linear");
            for file = [cfg.controller.fis_inner cfg.controller.fis_outer]
                fis = readfis(file);
                for suffix = ["_mf.png" "_surface.png" "_rules.csv"]
                    tc.verifyTrue(isfile(fullfile(folder, fis.Name + suffix)), fis.Name + suffix);
                end
                rules = readtable(fullfile(folder, fis.Name + "_rules.csv"), 'ReadRowNames', true, 'TextType', 'string');
                tc.verifySize(rules, [5 5]);
                tc.verifyTrue(all(ismember(rules{:, :}, [fis.Outputs(1).MembershipFunctions.Name]), 'all'));
                verify_light_background(tc, fullfile(folder, fis.Name + "_mf.png"));
            end
        end
    end
end

function verify_light_background(tc, file)
% Report figures must not follow a dark desktop theme.
gray = mean(double(imread(file)), 3);
tc.verifyGreaterThan(median(gray(:)), 200, file);
end
