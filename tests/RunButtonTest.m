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
