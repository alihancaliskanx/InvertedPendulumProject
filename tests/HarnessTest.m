classdef HarnessTest < matlab.unittest.TestCase

    methods (TestClassSetup)
        function setupPaths(~)
            add_project_paths();
        end
    end

    methods (Test)
        function lectureFig227(tc)
            r = run_simulation(lecture_cfg(1, 0.1, 1, Inf));
            ts = settle_time(r.t, r.angle, 0.01);
            tc.verifyGreaterThan(ts, 1.1);
            tc.verifyLessThan(ts, 1.9);
            tc.verifyGreaterThan(max(abs(r.u_cmd)), 1.7);
            tc.verifyLessThan(max(abs(r.u_cmd)), 2.5);
        end

        function lectureFig228(tc)
            % Values read off the lecture's Fig 2.28.
            r = run_simulation(lecture_cfg(2, 0.1, 1, Inf));
            tc.verifyEqual(r.angle(1), 0.1, 'AbsTol', 1e-12);
            tc.verifyGreaterThan(max(r.u_cmd), 2.9);
            tc.verifyLessThan(max(r.u_cmd), 3.7);
            tc.verifyGreaterThan(min(r.u_cmd), -1.8);
            tc.verifyLessThan(min(r.u_cmd), -1.2);
            tc.verifyGreaterThan(min(r.angle), -0.015);
            tc.verifyLessThan(min(r.angle), -0.006);
        end

        function lectureFig229(tc)
            r = run_simulation(lecture_cfg(2, 0.1, 5, Inf));
            ts = settle_time(r.t, r.angle, 0.01);
            tc.verifyGreaterThan(ts, 0.1);
            tc.verifyLessThan(ts, 0.45);
            tc.verifyGreaterThan(max(abs(r.u_cmd)), 12);
            tc.verifyLessThan(max(abs(r.u_cmd)), 18);
        end

        function lectureFig229WithForceLimit(tc)
            r = run_simulation(lecture_cfg(2, 0.1, 5, 20));
            ts = settle_time(r.t, r.angle, 0.01);
            tc.verifyGreaterThan(ts, 0.1);
            tc.verifyLessThan(ts, 0.45);
            tc.verifyGreaterThan(max(abs(r.u_cmd)), 12);
            tc.verifyLessThanOrEqual(max(abs(r.u_act)), 20 + 1e-9);
        end

        function forceLimitHolds(tc)
            cfg = lecture_cfg(2, 0.1, 10, 20);
            cfg.plant.x0(3) = 0.2;
            r = run_simulation(cfg);
            tc.verifyGreaterThan(max(abs(r.u_cmd)), 20);
            tc.verifyLessThanOrEqual(max(abs(r.u_act)), 20 + 1e-9);
        end

        function mirroredInitialAngle(tc)
            a = run_simulation(lecture_cfg(1, 0.1, 1, 20));
            cfg = lecture_cfg(1, 0.1, 1, 20);
            cfg.plant.x0(3) = -0.1;
            b = run_simulation(cfg);
            tc.verifyEqual(a.angle(1), 0.1, 'AbsTol', 1e-12);
            [tb, ib] = unique(b.t);
            tc.verifyEqual(interp1(tb, b.angle(ib), a.t), -a.angle, 'AbsTol', 1e-4);
        end

        function largeInitialAngleSaturates(tc)
            % 1.8 rad is beyond the error universe of +-pi/2, so only
            % "error is neglarge" fires and the output is the poslarge centre.
            cfg = lecture_cfg(1, 0.1, 1, 20);
            cfg.plant.x0(3) = 1.8;
            cfg.sim.t_stop = 0.05;
            r = run_simulation(cfg);
            tc.verifyEqual(r.u_cmd(1), 20, 'AbsTol', 0.05);
        end

        function pushRecovers(tc)
            cfg = lecture_cfg(2, 0.1, 5, 20);
            cfg.plant.x0 = zeros(4, 1);
            cfg.sim.t_stop = 4;
            cfg.disturbance.pushes = [1.0 2 0.1];
            r = run_simulation(cfg);
            during = r.t > 1.02 & r.t < 1.08;
            tc.verifyEqual(r.Fd(during), 2*ones(nnz(during), 1));
            tc.verifyGreaterThan(max(r.angle(r.t > 1)), 0.005);
            tc.verifyLessThan(settle_time(r.t, r.angle, 0.01), 3.5);
        end

        function unknownVariantRejected(tc)
            cfg = sim_config("linear");
            cfg.controller.name = "nonexistent";
            tc.verifyError(@() run_simulation(cfg), 'pendulum:unknownVariant');
        end

        function unknownFieldRejected(tc)
            cfg = sim_config("linear");
            cfg.actuator.limt = 10;
            tc.verifyError(@() run_simulation(cfg), 'pendulum:unknownField');
        end

        function scaffoldKeepsExistingFiles(tc)
            f = fullfile(fileparts(which('pendulum_sim')), 'modules', 'actuator.slx');
            before = dir(f).datenum;
            created = scaffold_project();
            tc.verifyEmpty(created);
            tc.verifyEqual(dir(f).datenum, before);
        end

        function defaultFisIsLecture9(tc)
            cfg = sim_config("linear");
            used = readfis(cfg.controller.fis_inner);
            ref = build_lecture9_fis();
            opt = evalfisOptions('OutOfRangeInputValueMessage', 'none');
            [E, D] = meshgrid(linspace(-2, 2, 9), linspace(-1, 1, 9));
            X = [E(:) D(:)];
            tc.verifyEqual(evalfis(used, X, opt), evalfis(ref, X, opt), 'AbsTol', 1e-9);
        end

        function openLoopFalls(tc)
            cfg = sim_config("linear");
            cfg.controller.name = "open_loop";
            cfg.plant.x0 = zeros(4, 1);
            cfg.sim.t_stop = 10;
            r = run_simulation(cfg);
            tc.verifyTrue(r.fallen);
            tc.verifyLessThan(r.t(end), 10);
            tc.verifyGreaterThan(abs(r.angle(end)), pi/2);
            after = r.t > cfg.reference.step_time;
            tc.verifyEqual(r.u_cmd(after), cfg.reference.amplitude*ones(nnz(after), 1), 'AbsTol', 1e-12);
            % A force to the right accelerates the cart under the rod, so the rod tips left.
            tc.verifyLessThan(r.angle(end), 0);
        end

        function posRefFollowsConfig(tc)
            cfg = sim_config("linear");
            cfg.reference.step_time = 0.5;
            cfg.reference.amplitude = 0.3;
            cfg.sim.t_stop = 1;
            r = run_simulation(cfg);
            before = r.t < 0.5;
            after = r.t > 0.5;
            tc.verifyEqual(r.pos_ref(before), zeros(nnz(before), 1));
            tc.verifyEqual(r.pos_ref(after), 0.3*ones(nnz(after), 1));
        end

        function monitorStopsOnTrackLimit(tc)
            cfg = lecture_cfg(1, 0.1, 1, Inf);
            cfg.monitor.track_limit = 0.01;
            r = run_simulation(cfg);
            tc.verifyTrue(r.fallen);
            tc.verifyLessThan(r.t(end), cfg.sim.t_stop);
        end

        function lectureRunNotFallen(tc)
            cfg = lecture_cfg(1, 0.1, 1, Inf);
            r = run_simulation(cfg);
            tc.verifyFalse(r.fallen);
            tc.verifyEqual(r.t(end), cfg.sim.t_stop, 'AbsTol', 1e-9);
        end

        function zeroCrossingDisabled(tc)
            load_system('pendulum_sim');
            tc.verifyEqual(get_param('pendulum_sim', 'ZeroCrossControl'), 'DisableAll');
        end

        function scopesPresent(tc)
            load_system('pendulum_sim');
            names = get_param(find_system('pendulum_sim', 'SearchDepth', 1, 'BlockType', 'Scope'), 'Name');
            tc.verifyEqual(sort(string(names)), ["angle"; "force"; "position"; "push"]);
        end

        function unknownReferenceFieldRejected(tc)
            cfg = sim_config("linear");
            cfg.reference.amplitud = 1;
            try
                run_simulation(cfg);
                tc.verifyFail('No error was raised.');
            catch err
                tc.verifyEqual(err.identifier, 'pendulum:unknownField');
                tc.verifySubstring(err.message, 'reference.amplitud');
            end
        end

        function resultArraysMatchTime(tc)
            for name = ["open_loop" "fuzzy_angle" "fuzzy_cascade" "pid_cascade" "lut_cascade"]
                cfg = sim_config("linear");
                cfg.controller.name = name;
                cfg.sim.t_stop = 2;
                r = run_simulation(cfg);
                fields = setdiff(fieldnames(r), {'t', 'fallen'});
                for k = 1:numel(fields)
                    tc.verifySize(r.(fields{k}), [numel(r.t) 1], name + " " + fields{k});
                end
            end
        end

        function variableSetComplete(tc)
            names = sort(string(fieldnames(model_variables(sim_config("linear")))));
            expected = ["PLANT"; "CONTROLLER"; "plant_prm"; "x0"; "ctrl"; "ctrl_outer"; ...
                "fis_inner"; "fis_outer"; "act"; "dist_signal"; "ref_step"; "mon"; "pid"; "lut_inner"; "lut_outer"];
            tc.verifyEqual(names, sort(expected));
        end
    end
end

function ts = settle_time(t, angle, tol)
idx = find(abs(angle) >= tol, 1, 'last');
if isempty(idx)
    ts = t(1);
elseif idx == numel(t)
    ts = Inf;
else
    ts = t(idx + 1);
end
end

function cfg = lecture_cfg(g0, g1, h, limit)
cfg = sim_config("linear");
cfg.controller.name = "fuzzy_angle";
cfg.plant.x0 = [0; 0; 0.1; 0];
cfg.sim.t_stop = 3;
cfg.controller.g0 = g0;
cfg.controller.g1 = g1;
cfg.controller.h = h;
cfg.actuator.limit = limit;
end
