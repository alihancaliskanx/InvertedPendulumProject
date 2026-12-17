classdef MultibodyPlantTest < matlab.unittest.TestCase

    methods (TestClassSetup)
        function setupPaths(~)
            add_project_paths();
        end
    end

    methods (Test)
        function stepMatchesLinearPlant(tc)
            verify_same_states(tc, sim_config("linear"), 1e-3);
        end

        function initialStateAndPushMatchLinearPlant(tc)
            cfg = sim_config("linear");
            cfg.controller.name = "fuzzy_angle";
            cfg.plant.x0 = [0.2; 0; 0.1; 0];
            cfg.disturbance.pushes = [1.5 2 0.1];
            cfg.sim.t_stop = 4;
            verify_same_states(tc, cfg, 1e-3);
        end

        function openLoopFallsLikeLinearPlant(tc)
            cfg = sim_config("linear");
            cfg.controller.name = "open_loop";
            lin = run_simulation(cfg);
            cfg.plant.name = "multibody";
            mb = run_simulation(cfg);
            tc.verifyTrue(lin.fallen && mb.fallen);
            tc.verifyEqual(mb.t(end), lin.t(end), 'AbsTol', 0.01);
            tc.verifyEqual(sign(mb.angle(end)), sign(lin.angle(end)));
        end

        function scriptedRunOpensNoExplorer(tc)
            % Mechanics Explorer is the 3D view of runs from the editor; scripted
            % runs keep it closed, which in batch MATLAB would only warn.
            cfg = sim_config("multibody");
            cfg.sim.t_stop = 1;
            tc.verifyWarningFree(@() run_simulation(cfg));
            load_system('pendulum_sim');
            tc.verifyEqual(get_param('pendulum_sim', 'SimMechanicsOpenEditorOnUpdate'), 'on');
        end

        function gravityAlongExplorerUpAxis(tc)
            % Mechanics Explorer shows +Z as up; a Y-up mechanism lies on its side
            % there, with the track hiding the cart and the rod.
            load_system('multibody_plant');
            tc.addTeardown(@() close_system('multibody_plant', 0));
            tc.verifyEqual(get_param('multibody_plant/mechanism', 'GravityVector'), '[0 0 -plant_prm(4)]');
        end

        function unknownPlantRejected(tc)
            cfg = sim_config("linear");
            cfg.plant.name = "rotary";
            tc.verifyError(@() run_simulation(cfg), 'pendulum:unknownVariant');
        end
    end
end

function verify_same_states(tc, cfg, tol)
lin = run_simulation(cfg);
cfg.plant.name = "multibody";
mb = run_simulation(cfg);
t = (0:0.01:cfg.sim.t_stop)';
for name = ["pos" "pos_dot" "angle" "angle_dot"]
    tc.verifyLessThanOrEqual(max(abs(on_grid(mb, name, t) - on_grid(lin, name, t))), tol, name);
end
end

function y = on_grid(r, name, t)
[tu, k] = unique(r.t);
y = interp1(tu, r.(name)(k), t);
end
