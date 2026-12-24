classdef RunButtonTest < matlab.unittest.TestCase

    properties
        names
    end

    methods (TestClassSetup)
        function setupPaths(tc)
            add_project_paths();
            tc.names = fieldnames(model_variables(sim_config("linear")));
        end
    end

    methods (TestMethodSetup)
        function clearModelVariables(tc)
            clear_base(tc.names);
            tc.addTeardown(@() clear_base(tc.names));
        end
    end

    methods (Test)
        function standaloneRunUsesDefaults(tc)
            bdclose('pendulum_sim');
            out = sim('pendulum_sim', 'StopTime', '2', 'EnablePacing', 'off');
            tc.verifyEqual(out.pos_ref_log(end), 1);
            tc.verifyEqual(evalin('base', 'exist(''ctrl'', ''var'')'), 1);
        end

        function directOpenWithoutPathsWorks(tc)
            root = fileparts(fileparts(mfilename('fullpath')));
            saved_path = path();
            tc.addTeardown(@() path(saved_path));
            tc.addTeardown(@() bdclose('pendulum_sim'));
            bdclose('pendulum_sim');
            rmpath(fullfile(root, 'src', 'sim'));
            tc.verifyEqual(exist('load_model_defaults', 'file'), 0);
            load_system(fullfile(root, 'models', 'pendulum_sim.slx'));
            set_param('pendulum_sim', 'SimulationCommand', 'update');
            tc.verifyEqual(exist('load_model_defaults', 'file'), 2);
            tc.verifyEqual(evalin('base', 'exist(''ctrl'', ''var'')'), 1);
        end

        function keepsBaseWorkspaceValues(tc)
            assignin('base', 'ref_step', struct('step_time', 0.5, 'amplitude', 0.4));
            out = sim('pendulum_sim', 'StopTime', '2', 'EnablePacing', 'off');
            tc.verifyEqual(out.pos_ref_log(end), 0.4);
        end

        function simulationInputWinsOverBase(tc)
            assignin('base', 'ref_step', struct('step_time', 0.5, 'amplitude', 0.4));
            cfg = sim_config("linear");
            cfg.sim.t_stop = 2;
            r = run_simulation(cfg);
            tc.verifyEqual(r.pos_ref(end), 1);
        end

        function rejectsWrongSizeWorkspaceValue(tc)
            assignin('base', 'x0', [0; 0]);
            tc.verifyError(@() load_model_defaults(), 'pendulum:badWorkspaceVariable');
        end

        function acceptsOtherLutGridSize(tc)
            vars = model_variables(sim_config("linear"));
            assignin('base', 'lut_inner', build_fis_table(vars.fis_inner, 33));
            assignin('base', 'lut_outer', build_fis_table(vars.fis_outer, 33));
            assignin('base', 'CONTROLLER', 5);
            out = sim('pendulum_sim', 'StopTime', '2', 'EnablePacing', 'off');
            tc.verifyEqual(out.tout(end), 2);
            tc.verifySize(evalin('base', 'lut_inner.table'), [33 33]);
        end

        function rejectsLutTableNotMatchingBreakpoints(tc)
            vars = model_variables(sim_config("linear"));
            lut = build_fis_table(vars.fis_inner, 33);
            lut.table = lut.table(1:32, :);
            assignin('base', 'lut_inner', lut);
            tc.verifyError(@() load_model_defaults(), 'pendulum:badWorkspaceVariable');
        end

        function rejectsMisspelledStructField(tc)
            assignin('base', 'ctrl', struct('g0', 2, 'g1', 0.1, 'H', 3));
            tc.verifyError(@() load_model_defaults(), 'pendulum:badWorkspaceVariable');
        end

        function rejectsMisspelledNestedField(tc)
            pid = sim_config("linear").controller.pid;
            pid.inner = rmfield(pid.inner, 'kp');
            pid.inner.Kp = 80;
            assignin('base', 'pid', pid);
            tc.verifyError(@() load_model_defaults(), 'pendulum:badWorkspaceVariable');
        end

        function openerUsesMultibodyPlantOnlyWithJava(tc)
            tc.addTeardown(@() bdclose('pendulum_sim'));
            open_pendulum_sim();
            plants = ["linear_plant" "multibody_plant"];
            expected = 1 + usejava('jvm');
            tc.verifyEqual(evalin('base', 'PLANT'), expected);
            set_param('pendulum_sim', 'SimulationCommand', 'update');
            tc.verifyEqual(get_param('pendulum_sim/plant', 'ActiveVariantBlock'), ...
                char("pendulum_sim/plant/" + plants(expected)));
        end

        function openerWidensOnlyTrackLimit(tc)
            tc.addTeardown(@() bdclose('pendulum_sim'));
            open_pendulum_sim();
            load_model_defaults();
            mon = evalin('base', 'mon');
            tc.verifyEqual(mon.track_limit, 100);
            tc.verifyEqual(mon.angle_limit, sim_config("linear").monitor.angle_limit);
        end

        function openerRunsWithoutStopTime(tc)
            tc.addTeardown(@() bdclose('pendulum_sim'));
            open_pendulum_sim();
            tc.verifyEqual(get_param('pendulum_sim', 'StopTime'), 'inf');
            tc.verifyEqual(get_param('pendulum_sim', 'Dirty'), 'off');
        end

        function multibodyPlantFromBaseCompiles(tc)
            tc.addTeardown(@() bdclose('pendulum_sim'));
            assignin('base', 'PLANT', 2);
            load_system('pendulum_sim');
            % Compiling runs the InitFcn checks and selects the plant. A batch
            % simulation of the opened model after an earlier one in the same
            % session stalls, so the Run itself is checked interactively.
            set_param('pendulum_sim', 'SimulationCommand', 'update');
            tc.verifyEqual(get_param('pendulum_sim/plant', 'ActiveVariantBlock'), ...
                'pendulum_sim/plant/multibody_plant');
        end

        function livePushAddsToScheduledPush(tc)
            cfg = sim_config("linear");
            cfg.disturbance.pushes = [0.5 2 0.1];
            vars = model_variables(cfg);
            assignin('base', 'dist_signal', vars.dist_signal);
            in = Simulink.SimulationInput('pendulum_sim');
            in = in.setBlockParameter('pendulum_sim/live_push', 'Value', '0.5');
            in = in.setModelParameter('StopTime', '1', 'EnablePacing', 'off');
            out = sim(in);
            tc.verifyEqual([min(out.fd_log(:)) max(out.fd_log(:))], [0.5 2.5], 'AbsTol', 1e-9);
        end

        function livePushReachesPlant(tc)
            in = Simulink.SimulationInput('pendulum_sim');
            in = in.setModelParameter('StopTime', '2', 'EnablePacing', 'off');
            live = sim(in.setBlockParameter('pendulum_sim/live_push', 'Value', '1'));
            scheduled = sim(in.setVariable('dist_signal', [0 1; 2 1]));
            tc.verifyEqual(live.state_log, scheduled.state_log, 'AbsTol', 1e-9);
        end

        function pushButtonsHoldLivePush(tc)
            load_system('pendulum_sim');
            for side = ["left" "right"]
                button = "pendulum_sim/push_" + side;
                binding = get_param(button, 'Binding');
                tc.verifyEqual(binding.BlockPath.getBlock(1), 'pendulum_sim/live_push');
                tc.verifyEqual(binding.ParamName, 'Value');
                tc.verifyEqual(get_param(button, 'ButtonType'), 'Momentary');
            end
            tc.verifyEqual(get_param('pendulum_sim/push_left', 'OnValue'), '-1');
            tc.verifyEqual(get_param('pendulum_sim/push_right', 'OnValue'), '1');
        end

        function pushGainScalesOnlyLivePush(tc)
            cfg = sim_config("linear");
            cfg.disturbance.pushes = [0.5 2 0.1];
            vars = model_variables(cfg);
            assignin('base', 'dist_signal', vars.dist_signal);
            in = Simulink.SimulationInput('pendulum_sim');
            in = in.setBlockParameter('pendulum_sim/live_push', 'Value', '0.5');
            in = in.setBlockParameter('pendulum_sim/push_gain', 'Gain', '3');
            in = in.setModelParameter('StopTime', '1', 'EnablePacing', 'off');
            out = sim(in);
            tc.verifyEqual([min(out.fd_log(:)) max(out.fd_log(:))], [1.5 3.5], 'AbsTol', 1e-9);
        end

        function pushGainTunesDuringRun(tc)
            s = simulation('pendulum_sim');
            tc.addTeardown(@() end_run(s));
            s = setModelParameter(s, 'StopTime', '2', 'EnablePacing', 'off');
            s = setBlockParameter(s, 'pendulum_sim/live_push', 'Value', '1');
            step(s, 'PauseTime', 1);
            s = setBlockParameter(s, 'pendulum_sim/push_gain', 'Gain', '3');
            step(s, 'PauseTime', 2);
            out = s.SimulationOutput;
            fd = out.fd_log(:);
            tc.verifyEqual([min(fd(out.tout < 0.99)) max(fd(out.tout < 0.99))], [1 1]);
            tc.verifyEqual([min(fd(out.tout > 1.01)) max(fd(out.tout > 1.01))], [3 3]);
        end

        function shortClickPushesForMinimumTime(tc)
            s = simulation('pendulum_sim');
            tc.addTeardown(@() end_run(s));
            s = setModelParameter(s, 'StopTime', '2', 'EnablePacing', 'off');
            step(s, 'PauseTime', 1);
            s = setBlockParameter(s, 'pendulum_sim/live_push', 'Value', '1');
            step(s, 'NumberOfSteps', 1);
            s = setBlockParameter(s, 'pendulum_sim/live_push', 'Value', '0');
            step(s, 'PauseTime', 2);
            [start, duration, values] = live_push_span(tc, s.SimulationOutput);
            tc.verifyEqual(start, 1, 'AbsTol', 2e-3);
            tc.verifyEqual(duration, 0.2, 'AbsTol', 1e-3);
            tc.verifyEqual(values, 1);
        end

        function heldPushEndsOnRelease(tc)
            s = simulation('pendulum_sim');
            tc.addTeardown(@() end_run(s));
            s = setModelParameter(s, 'StopTime', '2.5', 'EnablePacing', 'off');
            step(s, 'PauseTime', 1);
            s = setBlockParameter(s, 'pendulum_sim/live_push', 'Value', '1');
            step(s, 'PauseTime', 1.5);
            s = setBlockParameter(s, 'pendulum_sim/live_push', 'Value', '0');
            step(s, 'PauseTime', 2.5);
            [start, duration, values] = live_push_span(tc, s.SimulationOutput);
            tc.verifyEqual(start, 1, 'AbsTol', 2e-3);
            tc.verifyEqual(duration, 0.5, 'AbsTol', 1e-3);
            tc.verifyEqual(values, 1);
        end

        function gainSliderSetsPushGain(tc)
            load_system('pendulum_sim');
            binding = get_param('pendulum_sim/push_gain_slider', 'Binding');
            tc.verifyEqual(binding.BlockPath.getBlock(1), 'pendulum_sim/push_gain');
            tc.verifyEqual(binding.ParamName, 'Gain');
            tc.verifyEqual(get_param('pendulum_sim/push_gain_slider', 'Limits'), [0 1 10]);
            tc.verifyEqual(get_param('pendulum_sim/push_gain', 'Gain'), '1');
        end

        function batchRunLeavesBaseUntouched(tc)
            cfg = sim_config("linear");
            cfg.sim.t_stop = 2;
            run_simulation(cfg);
            tc.verifyEqual(evalin('base', 'exist(''ctrl'', ''var'')'), 0);
        end

        function runSimulationIsUnpaced(tc)
            load_system('pendulum_sim');
            tc.verifyEqual(get_param('pendulum_sim', 'EnablePacing'), 'on');
            % 10 s of simulated time would take at least 10 s if paced.
            cfg = sim_config("linear");
            cfg.sim.t_stop = 10;
            run_simulation(cfg);
            start = tic;
            run_simulation(cfg);
            tc.verifyLessThan(toc(start), 8);
        end
    end
end

function clear_base(names)
evalin('base', ['clear ' strjoin(names', ' ')]);
end

function [start, duration, values] = live_push_span(tc, out)
% Start and length of the single push in fd_log; the push ends at the first
% logged step without it.
fd = out.fd_log(:);
on = find(fd ~= 0);
tc.assertNotEmpty(on);
tc.verifyTrue(all(diff(on) == 1));
start = out.tout(on(1));
duration = out.tout(on(end) + 1) - start;
values = unique(fd(on));
end

function end_run(s)
% A failed check leaves the run paused, which blocks the later tests.
if string(s.Status) ~= "inactive"
    terminate(s);
end
end
