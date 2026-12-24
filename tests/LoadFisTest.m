classdef LoadFisTest < matlab.unittest.TestCase

    methods (TestClassSetup)
        function setupPaths(~)
            add_project_paths();
        end
    end

    methods (Test)
        function followsFileChanges(tc)
            folder = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            file = fullfile(folder, 'angle.fis');
            fis = readfis('linear_angle.fis');
            writeFIS(fis, file);
            x = [-1 -0.5];
            a = load_fis(file);
            tc.verifyEqual(evalfis(a, x), evalfis(fis, x));
            tc.verifyEqual(evalfis(load_fis(file), x), evalfis(fis, x));

            fis.Outputs(1).MembershipFunctions(5).Parameters = [0 20 30];
            writeFIS(fis, file);
            b = load_fis(file);
            tc.verifyEqual(evalfis(b, x), evalfis(fis, x));
            tc.verifyNotEqual(evalfis(b, x), evalfis(a, x));
        end

        function findsFilesOnThePath(tc)
            fis = load_fis("linear_position.fis");
            tc.verifyEqual(fis.Name, "linear_position");
        end
    end
end
