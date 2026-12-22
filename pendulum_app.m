classdef pendulum_app < matlab.apps.AppBase
% Interactive control panel with both real-time live animation and Simulink runs.

    properties (Access = public)
        UIFigure            matlab.ui.Figure
        MainGrid            matlab.ui.container.GridLayout
        ControlPanel        matlab.ui.container.Panel
        ControlGrid         matlab.ui.container.GridLayout
        ControllerDropDown  matlab.ui.control.DropDown
        PlantDropDown       matlab.ui.control.DropDown
        StepAmplitudeField  matlab.ui.control.NumericEditField
        StopTimeField       matlab.ui.control.NumericEditField
        CartMassField       matlab.ui.control.NumericEditField
        RodMassField        matlab.ui.control.NumericEditField
        RodLengthField      matlab.ui.control.NumericEditField
        PushForceField      matlab.ui.control.NumericEditField
        LiveButton          matlab.ui.control.Button
        PushLeftButton      matlab.ui.control.Button
        PushRightButton     matlab.ui.control.Button
        RunButton           matlab.ui.control.Button
        ResetButton         matlab.ui.control.Button
        StatusLabel         matlab.ui.control.Label
        RightGrid           matlab.ui.container.GridLayout
        AnimAxes            matlab.ui.control.UIAxes
        PlotGrid            matlab.ui.container.GridLayout
        PositionAxes        matlab.ui.control.UIAxes
        AngleAxes           matlab.ui.control.UIAxes
        ForceAxes           matlab.ui.control.UIAxes
        LastResult          struct = struct()
    end

    properties (Access = private)
        LiveTimer           timer
        LiveRunning         logical = false
        LiveTime            double = 0
        LiveState           double = zeros(4, 1)
        LiveUAct            double = 0
        LiveIntAngle        double = 0
        LiveIntPos          double = 0
        LivePushDir         double = 0
        LivePushUntil       double = 0
        LiveHistoryT        double = zeros(0, 1)
        LiveHistoryPos      double = zeros(0, 1)
        LiveHistoryRef      double = zeros(0, 1)
        LiveHistoryAngle    double = zeros(0, 1)
        LiveHistoryForce    double = zeros(0, 1)
        InnerInterp
        OuterInterp
        CartPatch
        RodLine
        PivotMarker
        PushLine
        TargetLine
        PosRefLine
        PosLine
        AngleLine
        ForceLine
    end

    methods (Access = public)
        function app = pendulum_app(visible)
            arguments
                visible (1,1) string {mustBeMember(visible, ["on" "off"])} = "on"
            end
            add_project_paths();
            initFuzzyInterpolants(app);
            createComponents(app, visible);
            resetDefaults(app);
            registerApp(app, app.UIFigure);
        end

        function delete(app)
            stopLive(app);
            if ~isempty(app.UIFigure) && isvalid(app.UIFigure)
                delete(app.UIFigure);
            end
        end

        function cfg = buildConfig(app)
            cfg = sim_config(string(app.PlantDropDown.Value));
            cfg.controller.name = string(app.ControllerDropDown.Value);
            cfg.reference.amplitude = app.StepAmplitudeField.Value;
            cfg.sim.t_stop = app.StopTimeField.Value;
            cfg.plant.prm(1:3) = [app.CartMassField.Value; ...
                app.RodMassField.Value; app.RodLengthField.Value];
            if app.PushForceField.Value ~= 0
                cfg.disturbance.pushes = [10 app.PushForceField.Value 0.2];
            end
        end

        function res = runCurrent(app)
            stopLive(app);
            app.StatusLabel.Text = 'Running Simulink simulation...';
            drawnow limitrate;
            cfg = buildConfig(app);
            res = run_simulation(cfg);
            app.LastResult = res;
            updateSimulinkPlots(app, res);
            updateMetrics(app, res);
            drawCartPose(app, res.pos(end), res.angle(end), 0, cfg.reference.amplitude, cfg.plant.prm(3));
        end

        function startLive(app)
            if app.LiveRunning
                return
            end
            resetLiveState(app);
            app.LiveRunning = true;
            app.LiveButton.Text = 'Stop Live';
            app.StatusLabel.Text = 'Live mode active (use Push Left / Push Right).';
            app.LiveTimer = timer( ...
                'ExecutionMode', 'fixedSpacing', ...
                'Period', 0.025, ...
                'TimerFcn', @(~, ~) app.onLiveTick());
            start(app.LiveTimer);
        end

        function stopLive(app)
            app.LiveRunning = false;
            if ~isempty(app.LiveTimer) && isvalid(app.LiveTimer)
                stop(app.LiveTimer);
                delete(app.LiveTimer);
            end
            app.LiveTimer = timer.empty;
            if ~isempty(app.LiveButton) && isvalid(app.LiveButton)
                app.LiveButton.Text = 'Start Live';
            end
        end

        function triggerPush(app, direction)
            % Applies an immediate 0.25 s push pulse at the rod tip.
            mag = max(abs(app.PushForceField.Value), 1.0);
            if app.PushForceField.Value == 0
                app.PushForceField.Value = mag;
            end
            app.LivePushDir = sign(direction);
            app.LivePushUntil = app.LiveTime + 0.25;
        end

        function state = stepLive(app, dt)
            cfg = buildConfig(app);
            prm = cfg.plant.prm;
            ctrl_name = cfg.controller.name;
            pos_ref = cfg.reference.amplitude;

            n_sub = max(1, ceil(dt/0.0025));
            h = dt/n_sub;
            u_cmd = 0;
            Fd = 0;

            for s = 1:n_sub
                if app.LiveTime <= app.LivePushUntil
                    Fd = app.LivePushDir * abs(app.PushForceField.Value);
                else
                    Fd = 0;
                end
                [u_cmd, e_ang, e_pos] = evalController(app, ctrl_name, app.LiveState, pos_ref, cfg);
                u_sat = min(max(u_cmd, -cfg.actuator.limit), cfg.actuator.limit);
                app.LiveUAct = app.LiveUAct + h * cfg.actuator.pole * (u_sat - app.LiveUAct);

                k1 = linear_pendulum_dynamics(app.LiveState, app.LiveUAct, Fd, prm);
                k2 = linear_pendulum_dynamics(app.LiveState + 0.5*h*k1, app.LiveUAct, Fd, prm);
                k3 = linear_pendulum_dynamics(app.LiveState + 0.5*h*k2, app.LiveUAct, Fd, prm);
                k4 = linear_pendulum_dynamics(app.LiveState + h*k3, app.LiveUAct, Fd, prm);
                app.LiveState = app.LiveState + (h/6)*(k1 + 2*k2 + 2*k3 + k4);

                app.LiveIntAngle = app.LiveIntAngle + h * e_ang;
                app.LiveIntPos = app.LiveIntPos + h * e_pos;
                app.LiveTime = app.LiveTime + h;
            end

            state = app.LiveState;
            app.LiveHistoryT(end+1, 1) = app.LiveTime;
            app.LiveHistoryPos(end+1, 1) = state(1);
            app.LiveHistoryRef(end+1, 1) = pos_ref;
            app.LiveHistoryAngle(end+1, 1) = state(3);
            app.LiveHistoryForce(end+1, 1) = app.LiveUAct;

            keep = app.LiveHistoryT >= app.LiveTime - 15;
            app.LiveHistoryT = app.LiveHistoryT(keep);
            app.LiveHistoryPos = app.LiveHistoryPos(keep);
            app.LiveHistoryRef = app.LiveHistoryRef(keep);
            app.LiveHistoryAngle = app.LiveHistoryAngle(keep);
            app.LiveHistoryForce = app.LiveHistoryForce(keep);

            drawCartPose(app, state(1), state(3), Fd, pos_ref, prm(3));
            updateLivePlots(app);

            if abs(state(3)) > pi/2
                stopLive(app);
                app.StatusLabel.Text = sprintf('Rod fell at t = %.2f s. Press Start Live to restart.', app.LiveTime);
            else
                app.StatusLabel.Text = sprintf( ...
                    'Live t = %.2f s | pos = %.2f m\nangle = %.3f rad | u = %.2f N | Fd = %.1f N', ...
                    app.LiveTime, state(1), state(3), u_cmd, Fd);
            end
        end

        function resetDefaults(app)
            stopLive(app);
            cfg = sim_config("linear");
            app.ControllerDropDown.Value = char(cfg.controller.name);
            app.PlantDropDown.Value = char(cfg.plant.name);
            app.StepAmplitudeField.Value = cfg.reference.amplitude;
            app.StopTimeField.Value = cfg.sim.t_stop;
            app.CartMassField.Value = cfg.plant.prm(1);
            app.RodMassField.Value = cfg.plant.prm(2);
            app.RodLengthField.Value = cfg.plant.prm(3);
            app.PushForceField.Value = 2.0;
            resetLiveState(app);
            drawCartPose(app, 0, 0, 0, cfg.reference.amplitude, cfg.plant.prm(3));
            app.StatusLabel.Text = 'Ready. Press Start Live for instant real-time control.';
        end
    end

    methods (Access = private)
        function initFuzzyInterpolants(app)
            cfg = sim_config("linear");
            ti = build_fis_table(readfis(cfg.controller.fis_inner), cfg.controller.lut_points);
            to = build_fis_table(readfis(cfg.controller.fis_outer), cfg.controller.lut_points);
            app.InnerInterp = griddedInterpolant({ti.bp1, ti.bp2}, ti.table, 'linear', 'nearest');
            app.OuterInterp = griddedInterpolant({to.bp1, to.bp2}, to.table, 'linear', 'nearest');
        end

        function resetLiveState(app)
            app.LiveTime = 0;
            app.LiveState = zeros(4, 1);
            app.LiveUAct = 0;
            app.LiveIntAngle = 0;
            app.LiveIntPos = 0;
            app.LivePushDir = 0;
            app.LivePushUntil = -1;
            app.LiveHistoryT = zeros(0, 1);
            app.LiveHistoryPos = zeros(0, 1);
            app.LiveHistoryRef = zeros(0, 1);
            app.LiveHistoryAngle = zeros(0, 1);
            app.LiveHistoryForce = zeros(0, 1);
            initLivePlotLines(app);
        end

        function onLiveTick(app)
            if ~app.LiveRunning || isempty(app.UIFigure) || ~isvalid(app.UIFigure)
                stopLive(app);
                return
            end
            stepLive(app, 0.025);
            drawnow limitrate;
        end

        function toggleLive(app)
            if app.LiveRunning
                stopLive(app);
                app.StatusLabel.Text = 'Live mode paused.';
            else
                startLive(app);
            end
        end

        function [u_cmd, e_ang, e_pos] = evalController(app, name, x, pos_ref, cfg)
            pos = x(1); pos_dot = x(2); ang = x(3); ang_dot = x(4);
            e_pos = pos_ref - pos;
            e_ang = -ang;
            switch name
                case "open_loop"
                    u_cmd = pos_ref;
                case "pid_cascade"
                    po = cfg.controller.pid.outer;
                    pi_c = cfg.controller.pid.inner;
                    lim = cfg.controller.outer.ref_limit;
                    ref = min(max(po.kp*e_pos + po.ki*app.LiveIntPos + po.kd*(-pos_dot), -lim), lim);
                    e_ang = ref - ang;
                    u_cmd = -(pi_c.kp*e_ang + pi_c.ki*app.LiveIntAngle + pi_c.kd*(-ang_dot));
                otherwise
                    co = cfg.controller.outer;
                    ci = cfg.controller;
                    ref_raw = co.h * app.OuterInterp(co.g0*e_pos, co.g1*(-pos_dot));
                    ref = min(max(ref_raw, -co.ref_limit), co.ref_limit);
                    e_ang = ref - ang;
                    u_cmd = ci.h * app.InnerInterp(ci.g0*e_ang, ci.g1*(-ang_dot));
            end
        end

        function createComponents(app, visible)
            app.UIFigure = uifigure('Visible', visible, ...
                'Name', 'Inverted Pendulum Control Panel', ...
                'Position', [80 80 1120 720]);
            app.MainGrid = uigridlayout(app.UIFigure, [1 2]);
            app.MainGrid.ColumnWidth = {300, '1x'};

            app.ControlPanel = uipanel(app.MainGrid, 'Title', 'Simulation Controls');
            app.ControlPanel.Layout.Row = 1;
            app.ControlPanel.Layout.Column = 1;

            app.ControlGrid = uigridlayout(app.ControlPanel, [13 2]);
            app.ControlGrid.ColumnWidth = {'1x', 120};
            app.ControlGrid.RowHeight = [repmat({28}, 1, 8), {36, 36, 34, 32}, {'1x'}];

            addRowLabel(app, 1, 'Controller');
            app.ControllerDropDown = uidropdown(app.ControlGrid, ...
                'Items', {'FLC', 'PID', 'LUT', 'Open Loop'}, ...
                'ItemsData', {'fuzzy_cascade', 'pid_cascade', 'lut_cascade', 'open_loop'}, ...
                'Value', 'fuzzy_cascade');
            app.ControllerDropDown.Layout.Row = 1;
            app.ControllerDropDown.Layout.Column = 2;

            addRowLabel(app, 2, 'Simulink Plant');
            app.PlantDropDown = uidropdown(app.ControlGrid, ...
                'Items', {'Equation', 'Multibody'}, ...
                'ItemsData', {'linear', 'multibody'}, ...
                'Value', 'linear');
            app.PlantDropDown.Layout.Row = 2;
            app.PlantDropDown.Layout.Column = 2;

            app.StepAmplitudeField = addNumericRow(app, 3, 'Target pos (m)', 1.0, [-3 3]);
            app.StopTimeField = addNumericRow(app, 4, 'Simulink stop (s)', 20.0, [2 120]);
            app.CartMassField = addNumericRow(app, 5, 'Cart mass M (kg)', 1.0, [0.2 5.0]);
            app.RodMassField = addNumericRow(app, 6, 'Rod mass m (kg)', 0.5, [0.1 2.5]);
            app.RodLengthField = addNumericRow(app, 7, 'Half-length l (m)', 0.5, [0.2 2.0]);
            app.PushForceField = addNumericRow(app, 8, 'Push force (N)', 2.0, [0 10]);

            app.LiveButton = uibutton(app.ControlGrid, 'push', ...
                'Text', 'Start Live', ...
                'FontWeight', 'bold', ...
                'ButtonPushedFcn', @(~, ~) app.toggleLive());
            app.LiveButton.Layout.Row = 9;
            app.LiveButton.Layout.Column = [1 2];

            app.PushLeftButton = uibutton(app.ControlGrid, 'push', ...
                'Text', '<< Push Left', ...
                'ButtonPushedFcn', @(~, ~) app.triggerPush(-1));
            app.PushLeftButton.Layout.Row = 10;
            app.PushLeftButton.Layout.Column = 1;

            app.PushRightButton = uibutton(app.ControlGrid, 'push', ...
                'Text', 'Push Right >>', ...
                'ButtonPushedFcn', @(~, ~) app.triggerPush(1));
            app.PushRightButton.Layout.Row = 10;
            app.PushRightButton.Layout.Column = 2;

            app.RunButton = uibutton(app.ControlGrid, 'push', ...
                'Text', 'Run Simulink', ...
                'ButtonPushedFcn', @(~, ~) app.runCurrent());
            app.RunButton.Layout.Row = 11;
            app.RunButton.Layout.Column = 1;

            app.ResetButton = uibutton(app.ControlGrid, 'push', ...
                'Text', 'Reset', ...
                'ButtonPushedFcn', @(~, ~) app.resetDefaults());
            app.ResetButton.Layout.Row = 11;
            app.ResetButton.Layout.Column = 2;

            app.StatusLabel = uilabel(app.ControlGrid, ...
                'Text', 'Ready.', ...
                'WordWrap', 'on', ...
                'VerticalAlignment', 'top');
            app.StatusLabel.Layout.Row = 13;
            app.StatusLabel.Layout.Column = [1 2];

            app.RightGrid = uigridlayout(app.MainGrid, [2 1]);
            app.RightGrid.Layout.Row = 1;
            app.RightGrid.Layout.Column = 2;
            app.RightGrid.RowHeight = {'1.1x', '1.4x'};

            app.AnimAxes = uiaxes(app.RightGrid);
            app.AnimAxes.Layout.Row = 1;
            title(app.AnimAxes, 'Real-Time Cart-Pole View');
            xlabel(app.AnimAxes, 'Position (m)');
            ylabel(app.AnimAxes, 'Height (m)');
            axis(app.AnimAxes, 'equal');
            ylim(app.AnimAxes, [-0.2 1.5]);
            xlim(app.AnimAxes, [-2.5 3.5]);
            grid(app.AnimAxes, 'on');
            hold(app.AnimAxes, 'on');
            plot(app.AnimAxes, [-20 20], [0 0], 'k-', 'LineWidth', 1.5);
            app.TargetLine = plot(app.AnimAxes, [1 1], [-0.1 1.4], 'g--', 'LineWidth', 1.2);
            app.CartPatch = patch(app.AnimAxes, [-0.2 0.2 0.2 -0.2], [0 0 0.2 0.2], [0.25 0.45 0.75], 'EdgeColor', 'none');
            app.RodLine = plot(app.AnimAxes, [0 0], [0.2 1.2], '-', 'LineWidth', 4, 'Color', [0.85 0.35 0.1]);
            app.PivotMarker = plot(app.AnimAxes, 0, 0.2, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 6);
            app.PushLine = plot(app.AnimAxes, [NaN NaN], [NaN NaN], 'r-', 'LineWidth', 3);
            hold(app.AnimAxes, 'off');

            app.PlotGrid = uigridlayout(app.RightGrid, [3 1]);
            app.PlotGrid.Layout.Row = 2;

            app.PositionAxes = uiaxes(app.PlotGrid);
            app.PositionAxes.Layout.Row = 1;
            ylabel(app.PositionAxes, 'Pos (m)');
            grid(app.PositionAxes, 'on');

            app.AngleAxes = uiaxes(app.PlotGrid);
            app.AngleAxes.Layout.Row = 2;
            ylabel(app.AngleAxes, 'Angle (rad)');
            grid(app.AngleAxes, 'on');

            app.ForceAxes = uiaxes(app.PlotGrid);
            app.ForceAxes.Layout.Row = 3;
            xlabel(app.ForceAxes, 'Time (s)');
            ylabel(app.ForceAxes, 'Force (N)');
            grid(app.ForceAxes, 'on');
        end

        function initLivePlotLines(app)
            cla(app.PositionAxes);
            hold(app.PositionAxes, 'on');
            app.PosRefLine = plot(app.PositionAxes, NaN, NaN, 'k--', 'DisplayName', 'Ref');
            app.PosLine = plot(app.PositionAxes, NaN, NaN, 'LineWidth', 1.2, 'DisplayName', 'Pos');
            hold(app.PositionAxes, 'off');
            grid(app.PositionAxes, 'on');

            cla(app.AngleAxes);
            app.AngleLine = plot(app.AngleAxes, NaN, NaN, 'LineWidth', 1.2);
            grid(app.AngleAxes, 'on');

            cla(app.ForceAxes);
            app.ForceLine = plot(app.ForceAxes, NaN, NaN, 'LineWidth', 1.2);
            grid(app.ForceAxes, 'on');
        end

        function updateLivePlots(app)
            set(app.PosRefLine, 'XData', app.LiveHistoryT, 'YData', app.LiveHistoryRef);
            set(app.PosLine, 'XData', app.LiveHistoryT, 'YData', app.LiveHistoryPos);
            set(app.AngleLine, 'XData', app.LiveHistoryT, 'YData', app.LiveHistoryAngle);
            set(app.ForceLine, 'XData', app.LiveHistoryT, 'YData', app.LiveHistoryForce);
        end

        function drawCartPose(app, pos, angle, Fd, pos_ref, l)
            cart_w = 0.4;
            cart_h = 0.2;
            tip_x = pos + 2*l*sin(angle);
            tip_y = cart_h + 2*l*cos(angle);
            set(app.TargetLine, 'XData', [pos_ref pos_ref]);
            set(app.CartPatch, 'XData', pos + [-cart_w/2 cart_w/2 cart_w/2 -cart_w/2]);
            set(app.RodLine, 'XData', [pos tip_x], 'YData', [cart_h tip_y]);
            set(app.PivotMarker, 'XData', pos, 'YData', cart_h);
            if Fd ~= 0
                span = 0.45 * sign(Fd);
                set(app.PushLine, 'XData', [tip_x - span, tip_x], 'YData', [tip_y, tip_y]);
            else
                set(app.PushLine, 'XData', [NaN NaN], 'YData', [NaN NaN]);
            end
            xlim(app.AnimAxes, [pos - 3, pos + 3]);
        end

        function addRowLabel(app, row, text)
            lbl = uilabel(app.ControlGrid, 'Text', text);
            lbl.Layout.Row = row;
            lbl.Layout.Column = 1;
        end

        function fld = addNumericRow(app, row, text, val, limits)
            addRowLabel(app, row, text);
            fld = uieditfield(app.ControlGrid, 'numeric', ...
                'Value', val, 'Limits', limits);
            fld.Layout.Row = row;
            fld.Layout.Column = 2;
        end

        function updateSimulinkPlots(app, res)
            cla(app.PositionAxes);
            hold(app.PositionAxes, 'on');
            plot(app.PositionAxes, res.t, res.pos_ref, 'k--', 'DisplayName', 'Reference');
            plot(app.PositionAxes, res.t, res.pos, 'LineWidth', 1.2, 'DisplayName', 'Position');
            hold(app.PositionAxes, 'off');
            legend(app.PositionAxes, 'Location', 'best');
            grid(app.PositionAxes, 'on');

            cla(app.AngleAxes);
            hold(app.AngleAxes, 'on');
            plot(app.AngleAxes, res.t, res.ref, 'k--', 'DisplayName', 'Angle ref');
            plot(app.AngleAxes, res.t, res.angle, 'LineWidth', 1.2, 'DisplayName', 'Angle');
            hold(app.AngleAxes, 'off');
            legend(app.AngleAxes, 'Location', 'best');
            grid(app.AngleAxes, 'on');

            cla(app.ForceAxes);
            hold(app.ForceAxes, 'on');
            plot(app.ForceAxes, res.t, res.u_cmd, '--', 'DisplayName', 'Command');
            plot(app.ForceAxes, res.t, res.u_act, 'LineWidth', 1.2, 'DisplayName', 'Actuator');
            hold(app.ForceAxes, 'off');
            legend(app.ForceAxes, 'Location', 'best');
            grid(app.ForceAxes, 'on');
        end

        function updateMetrics(app, res)
            if res.fallen
                app.StatusLabel.Text = sprintf('Unstable (fell at t = %.2f s).', res.t(end));
                return
            end
            try
                m = step_metrics(res.t, res.pos, res.pos_ref, res.fallen);
                app.StatusLabel.Text = sprintf( ...
                    'OS: %.2f %%\ntr: %.2f s\nts (2%%): %.2f s\ness: %.2e m\nMax |u|: %.2f N', ...
                    m.overshoot, m.rise_time, m.settling_time, m.ess, max(abs(res.u_cmd)));
            catch
                app.StatusLabel.Text = sprintf('Done (max |u| = %.2f N).', max(abs(res.u_cmd)));
            end
        end
    end
end
