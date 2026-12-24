classdef SubmissionPackageTest < matlab.unittest.TestCase

    methods (TestClassSetup)
        function setupPaths(~)
            add_project_paths();
        end
    end

    methods (Test)
        function zipHoldsTrackedProjectFiles(tc)
            folder = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            zip_file = package_submission(["111" "222"], folder);
            tc.verifyEqual(string(zip_file), string(fullfile(folder, '111_222_MKT421_Project.zip')));
            unpacked = fullfile(folder, 'unpacked');
            files = erase(string(unzip(zip_file, unpacked)), string(unpacked) + filesep);
            for file = ["models/pendulum_sim.slx" "models/modules/multibody_plant.slx" ...
                    "fis/linear_angle.fis" "pendulum_app.mlapp" "app/pendulum_app.m" "open_pendulum_sim.m" ...
                    "src/sim/run_simulation.m" "README.md"]
                tc.verifyTrue(ismember(file, files), file);
            end
            left_out = startsWith(files, ["temp/" "results/" "report/"]) | contains(files, "slprj") | ...
                endsWith(files, [".slxc" "CLAUDE.md" "AGENTS.md"]);
            tc.verifyEmpty(files(left_out));
        end
    end
end
