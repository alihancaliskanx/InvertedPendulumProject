classdef AppLogicTest < matlab.unittest.TestCase

    properties
        Table
        Runs
    end

    methods (TestClassSetup)
        function setupPaths(~)
            add_project_paths();
        end

        function runComparison(tc)
            % The comparison and the live checks share these four runs.
            [tc.Table, tc.Runs] = app_compare(app_default_params());
        end
    end

    methods (Test)
        function defaultsComeFromSimConfig(tc)
            p = app_default_params();
            cfg = sim_config("linear");
            tc.verifyEqual(string(fieldnames(p))', ["controller" "plant" "M" "m" "l" ...
                "step_amplitude" "step_time" "t_stop" "theta0" "pid_inner_kp" "pid_inner_ki" "pid_inner_kd" ...
                "pid_outer_kp" "pid_outer_ki" "pid_outer_kd" "flc_inner_g0" "flc_inner_g1" "flc_inner_h" ...
                "flc_outer_g0" "flc_outer_g1" "flc_outer_h" "ref_limit" "lut_points" ...
                "lut_inner_g0" "lut_inner_g1" "lut_inner_h" "lut_outer_g0" "lut_outer_g1" "lut_outer_h" ...
                "lut_ref_limit" "push_magnitude" "push_time" "push_duration"]);
            tc.verifyEqual(p.controller, cfg.controller.name);
            tc.verifyEqual(p.plant, cfg.plant.name);
            tc.verifyEqual([p.M; p.m; p.l], cfg.plant.prm(1:3));
            tc.verifyEqual(p.pid_inner_kp, cfg.controller.pid.inner.kp);
            tc.verifyEqual(p.pid_outer_kd, cfg.controller.pid.outer.kd);
            tc.verifyEqual(p.flc_inner_h, cfg.controller.h);
            tc.verifyEqual(p.flc_outer_g1, cfg.controller.outer.g1);
            tc.verifyEqual(p.ref_limit, cfg.controller.outer.ref_limit);
            tc.verifyEqual(p.lut_points, cfg.controller.lut_points);
            tc.verifyEqual([p.lut_inner_g0 p.lut_inner_g1 p.lut_inner_h], [p.flc_inner_g0 p.flc_inner_g1 p.flc_inner_h]);
            tc.verifyEqual([p.lut_outer_g0 p.lut_outer_g1 p.lut_outer_h p.lut_ref_limit], ...
                [p.flc_outer_g0 p.flc_outer_g1 p.flc_outer_h p.ref_limit]);
            tc.verifyEqual(p.t_stop, cfg.sim.t_stop);
            tc.verifyEqual(p.theta0, 0);
            tc.verifyEqual([p.push_magnitude p.push_time p.push_duration], [0 10 0.2]);
        end

        function defaultConfigEqualsSimConfig(tc)
            cfg = app_config(app_default_params());
            tc.verifyEqual(cfg, sim_config("linear"));
            a = model_variables(cfg);
            b = model_variables(sim_config("linear"));
            for name = ["PLANT" "CONTROLLER" "pid" "ctrl" "ctrl_outer" "plant_prm" "ref_step" ...
                    "dist_signal" "act" "mon" "lut_inner" "lut_outer"]
                tc.verifyEqual(a.(name), b.(name), name);
            end
        end

        function changedParametersReachConfig(tc)
            p = app_default_params();
            p.controller = "pid_cascade";
            p.plant = "multibody";
            p.M = 1.5;
            p.l = 0.4;
            p.step_amplitude = -0.5;
            p.step_time = 2;
            p.t_stop = 12;
            p.theta0 = 5;
            p.pid_inner_kp = 50;
            p.pid_outer_ki = 0.01;
            p.flc_inner_g1 = 0.2;
            p.flc_outer_h = 0.2;
            p.ref_limit = 0.25;
            p.lut_points = 33;
            cfg = app_config(p);
            tc.verifyEqual(cfg.controller.name, "pid_cascade");
            tc.verifyEqual(cfg.plant.name, "multibody");
            tc.verifyEqual(cfg.plant.prm(1:3), [1.5; 0.5; 0.4]);
            tc.verifyEqual(cfg.reference, struct('step_time', 2, 'amplitude', -0.5));
            tc.verifyEqual(cfg.sim.t_stop, 12);
            tc.verifyEqual(cfg.plant.x0, [0; 0; deg2rad(5); 0]);
            tc.verifyEqual(cfg.controller.pid.inner.kp, 50);
            tc.verifyEqual(cfg.controller.pid.outer.ki, 0.01);
            tc.verifyEqual(cfg.controller.g1, 0.2);
            tc.verifyEqual(cfg.controller.outer.h, 0.2);
            tc.verifyEqual(cfg.controller.outer.ref_limit, 0.25);
            tc.verifyEqual(cfg.controller.lut_points, 33);
            vars = model_variables(cfg);
            tc.verifyEqual(vars.PLANT, 2);
            tc.verifyEqual(vars.CONTROLLER, 4);
            tc.verifyEqual(vars.pid.inner.kp, 50);
            tc.verifyEqual(live_init(p).state, cfg.plant.x0);
        end

        function lutGainsReachOnlyLutConfig(tc)
            p = app_default_params();
            p.lut_inner_h = 4;
            p.lut_outer_g1 = 0.3;
            p.lut_ref_limit = 0.2;
            p.flc_outer_h = 0.2;
            p.controller = "lut_cascade";
            lut = app_config(p).controller;
            tc.verifyEqual([lut.h lut.outer.g1 lut.outer.ref_limit lut.outer.h], [4 0.3 0.2 0.15]);
            p.controller = "fuzzy_cascade";
            flc = app_config(p).controller;
            tc.verifyEqual([flc.h flc.outer.g1 flc.outer.ref_limit flc.outer.h], [3 0.4 0.3 0.2]);
            p.controller = "pid_cascade";
            tc.verifyEqual(app_config(p).controller.outer.ref_limit, p.ref_limit);
            p.controller = "lut_cascade";
            live = live_init(p);
            tc.verifyEqual([live.ctrl.h live.ctrl_outer.g1], [4 0.3]);
        end

        function scheduledPushReachesConfig(tc)
            p = app_default_params();
            tc.verifySize(app_config(p).disturbance.pushes, [0 3]);
            p.push_magnitude = -1.5;
            p.push_time = 8;
            p.push_duration = 0.3;
            cfg = app_config(p);
            tc.verifyEqual(cfg.disturbance.pushes, [8 -1.5 0.3]);
            tc.verifyEqual(model_variables(cfg).dist_signal, [0 0; 8 -1.5; 8.3 0; 20 0], 'AbsTol', 1e-12);
        end

        function comparisonHasBriefFormat(tc)
            T = tc.Table;
            tc.verifyEqual(string(T.Properties.VariableNames), ["Controller" "Overshoot_pct" ...
                "RiseTime_s" "SettlingTime_s" "Ess_m" "MaxForce_N" "MaxAngle_rad" "Comment"]);
            tc.verifyEqual(T.Controller, ["Uncontrolled"; "PID"; "FLC"; "LUT"]);
            tc.verifyClass(T.Comment, 'string');
            tc.verifyEqual([tc.Runs.fallen], [true false false false]);
            tc.verifyTrue(all(isnan([T.Overshoot_pct(1) T.RiseTime_s(1) T.SettlingTime_s(1) T.Ess_m(1)])));
            tc.verifyEqual(T.Comment(1), "Unstable, rod falls");
            tc.verifyEqual(T.SettlingTime_s(2:4), [4.62; 6.09; 6.28], 'AbsTol', 0.01);
            tc.verifyEqual(T.Comment(2:4), ["Fastest settling"; "Stable"; "Lowest overshoot"]);
            tc.verifyEqual(T.MaxForce_N(2), max(abs(tc.Runs(2).u_cmd)));
        end

        function liveMatchesSimulink(tc)
            names = ["pid_cascade" "fuzzy_cascade" "lut_cascade"];
            for k = 1:3
                p = app_default_params();
                p.controller = names(k);
                l = run_live(p, 10, @(t) 0);
                r = tc.Runs(k + 1);
                [t, i] = unique(r.t);
                tc.verifyLessThan(max(abs(interp1(t, r.pos(i), l.t) - l.pos)), 0.01, names(k));
                tc.verifyLessThan(max(abs(interp1(t, r.angle(i), l.t) - l.angle)), 0.01, names(k));
                tc.verifyFalse(l.fallen, names(k));
            end
        end

        function liveFallsLikeSimulink(tc)
            p = app_default_params();
            p.controller = "open_loop";
            l = run_live(p, 10, @(t) 0);
            tc.verifyTrue(l.fallen);
            r = tc.Runs(1);
            % Both stop at the step where the rod passes the angle limit.
            tc.verifyEqual(l.t(find(l.fallen_at, 1)), r.t(end), 'AbsTol', 0.03);
            tc.verifyEqual(l.pos(end), l.pos(find(l.fallen_at, 1)));
        end

        function livePushMovesCartLikeSimulink(tc)
            p = app_default_params();
            % Eight frames of 25 ms; the margin keeps rounding of the frame
            % times from adding a ninth.
            live = run_live(p, 15, @(t) 2*(t > 10 - 1e-9 && t < 10.2 - 1e-9));
            after = live.t > 10;
            tc.verifyGreaterThan(max(abs(live.pos(after) - p.step_amplitude)), 0.3);
            tc.verifyEqual(max(live.Fd), 2);
            tc.verifyFalse(live.fallen);

            p.push_magnitude = 2;
            p.push_time = 10;
            p.push_duration = 0.2;
            % Longer than the live run, so every live sample can be interpolated.
            p.t_stop = 16;
            scheduled = run_live(p, 15, @(t) 0);
            tc.verifyLessThan(max(abs(scheduled.pos - live.pos)), 0.01);
            r = run_simulation(app_config(p));
            [t, i] = unique(r.t);
            tc.verifyLessThan(max(abs(interp1(t, r.pos(i), scheduled.t) - scheduled.pos)), 0.01);
        end

        function linearizedStability(tc)
            p = app_default_params();
            p.controller = "pid_cascade";
            info = stability_info(p);
            tc.verifyTrue(info.stable);
            tc.verifyEqual(info.dominant_pole, max(real(info.poles)));
            tc.verifyTrue(startsWith(info.text, "Kararlı ("));
            % Plant, actuator and inner integral; the outer integral has zero
            % gain and is left out.
            tc.verifyNumElements(info.poles, 6);
            p.pid_outer_ki = 0.02;
            tc.verifyNumElements(stability_info(p).poles, 7);

            p = app_default_params();
            p.controller = "pid_cascade";
            p.l = 1.2*p.l;
            info = stability_info(p);
            tc.verifyFalse(info.stable);
            tc.verifyEqual(info.dominant_pole, 0.068, 'AbsTol', 0.005);
            tc.verifyTrue(startsWith(info.text, "Kararsız ("));

            for name = ["fuzzy_cascade" "lut_cascade"]
                p.controller = name;
                p.l = app_default_params().l;
                tc.verifyTrue(stability_info(p).stable, name);
            end

            p.controller = "open_loop";
            info = stability_info(p);
            tc.verifyFalse(info.stable);
            tc.verifyEqual(info.dominant_pole, 4.427, 'AbsTol', 1e-3);
        end

        function pidStabilityLimits(tc)
            p = app_default_params();
            p.controller = "pid_cascade";
            limits = stability_limits(p);
            tc.verifyGreaterThan(limits.theta_max_deg, 1);
            tc.verifyLessThan(limits.theta_max_deg, 89);
            % The robustness study recovers a 2 N push.
            tc.verifyGreaterThan(limits.push_limit_N, 2);
        end

        function liveClipsFisInputs(tc)
            p = app_default_params();
            p.step_amplitude = 10;
            live = live_init(p);
            for k = 1:41
                [live, out] = live_step(live, 0, 0.025);
            end
            tc.verifyGreaterThan(out.pos_ref, 0);
            tc.verifyEqual(out.outer_in(1), 1);
            tc.verifyLessThanOrEqual(abs(out.ref), p.ref_limit);
            e = out.ref - out.state(3);
            tc.verifyEqual(out.inner_in, [p.flc_inner_g0*e, -p.flc_inner_g1*out.state(4)], 'AbsTol', 1e-12);
        end
    end
end

function l = run_live(p, t_end, push)
dt = 0.025;
n = round(t_end/dt);
live = live_init(p);
[l.t, l.pos, l.angle, l.Fd] = deal(zeros(n, 1));
l.fallen_at = false(n, 1);
for k = 1:n
    % The push is decided at the start of each frame, as the app does.
    [live, out] = live_step(live, push((k - 1)*dt), dt);
    l.t(k) = out.t;
    l.pos(k) = out.state(1);
    l.angle(k) = out.state(3);
    l.Fd(k) = out.Fd;
    l.fallen_at(k) = out.fallen;
end
l.fallen = out.fallen;
end
