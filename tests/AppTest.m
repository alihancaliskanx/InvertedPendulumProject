classdef AppTest < matlab.unittest.TestCase

    methods (TestClassSetup)
        function setupPaths(~)
            add_project_paths();
        end
    end

    methods (Test)
        function launchesAndBuildsConfig(tc)
            app = pendulum_app("off");
            tc.addTeardown(@() delete(app));

            cfg0 = app.buildConfig();
            tc.verifyEqual(cfg0.controller.name, "fuzzy_cascade");
            tc.verifyEqual(cfg0.plant.name, "linear");

            app.ControllerDropDown.Value = 'pid_cascade';
            app.StepAmplitudeField.Value = 0.5;
            app.CartMassField.Value = 1.2;
            app.PushForceField.Value = 1.5;

            cfg = app.buildConfig();
            tc.verifyEqual(cfg.controller.name, "pid_cascade");
            tc.verifyEqual(cfg.reference.amplitude, 0.5, 'AbsTol', 1e-12);
            tc.verifyEqual(cfg.plant.prm(1), 1.2, 'AbsTol', 1e-12);
            tc.verifyEqual(cfg.disturbance.pushes, [10 1.5 0.2], 'AbsTol', 1e-12);

            app.resetDefaults();
            tc.verifyEqual(app.buildConfig().controller.name, "fuzzy_cascade");
            tc.verifyEqual(app.buildConfig().disturbance.pushes, [10 2 0.2], 'AbsTol', 1e-12);
        end

        function liveStepRespondsImmediatelyToPush(tc)
            app = pendulum_app("off");
            tc.addTeardown(@() delete(app));

            app.StepAmplitudeField.Value = 0;
            app.PushForceField.Value = 2.0;
            app.triggerPush(1);
            for k = 1:10
                state = app.stepLive(0.025);
            end
            tc.verifyGreaterThan(abs(state(3)), 0.01);
            tc.verifyLessThan(abs(state(3)), pi/2);
        end

        function runsSimulationAndUpdatesPlots(tc)
            app = pendulum_app("off");
            tc.addTeardown(@() delete(app));

            app.ControllerDropDown.Value = 'pid_cascade';
            app.StopTimeField.Value = 12;
            app.PushForceField.Value = 0;
            res = app.runCurrent();

            tc.verifyFalse(res.fallen);
            tc.verifyEqual(numel(app.PositionAxes.Children), 2);
            tc.verifyEqual(numel(app.AngleAxes.Children), 2);
            tc.verifyEqual(numel(app.ForceAxes.Children), 2);
            tc.verifyTrue(contains(string(app.StatusLabel.Text), "ts"));
        end
    end
end
