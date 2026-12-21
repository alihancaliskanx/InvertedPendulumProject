classdef pendulum_app < matlab.apps.AppBase
% Interactive control panel for the linear inverted pendulum simulation.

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
        RunButton           matlab.ui.control.Button
        ResetButton         matlab.ui.control.Button
        StatusLabel         matlab.ui.control.Label
        PlotGrid            matlab.ui.container.GridLayout
        PositionAxes        matlab.ui.control.UIAxes
        AngleAxes           matlab.ui.control.UIAxes
        ForceAxes           matlab.ui.control.UIAxes
        LastResult          struct = struct()
    end

    methods (Access = public)
        function app = pendulum_app(visible)
            arguments
                visible (1,1) string {mustBeMember(visible, ["on" "off"])} = "on"
            end
            add_project_paths();
            createComponents(app, visible);
            resetDefaults(app);
            registerApp(app, app.UIFigure);
        end

        function delete(app)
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
            app.StatusLabel.Text = 'Running simulation...';
            drawnow limitrate;
            cfg = buildConfig(app);
            res = run_simulation(cfg);
            app.LastResult = res;
            updatePlots(app, res);
            updateMetrics(app, res);
        end

        function resetDefaults(app)
            cfg = sim_config("linear");
            app.ControllerDropDown.Value = char(cfg.controller.name);
            app.PlantDropDown.Value = char(cfg.plant.name);
            app.StepAmplitudeField.Value = cfg.reference.amplitude;
            app.StopTimeField.Value = cfg.sim.t_stop;
            app.CartMassField.Value = cfg.plant.prm(1);
            app.RodMassField.Value = cfg.plant.prm(2);
            app.RodLengthField.Value = cfg.plant.prm(3);
            app.PushForceField.Value = 0;
            app.StatusLabel.Text = 'Ready.';
        end
    end

    methods (Access = private)
        function createComponents(app, visible)
            app.UIFigure = uifigure('Visible', visible, ...
                'Name', 'Inverted Pendulum Control Panel', ...
                'Position', [100 100 1050 680]);
            app.MainGrid = uigridlayout(app.UIFigure, [1 2]);
            app.MainGrid.ColumnWidth = {290, '1x'};

            app.ControlPanel = uipanel(app.MainGrid, 'Title', 'Simulation Settings');
            app.ControlPanel.Layout.Row = 1;
            app.ControlPanel.Layout.Column = 1;

            app.ControlGrid = uigridlayout(app.ControlPanel, [11 2]);
            app.ControlGrid.ColumnWidth = {'1x', 120};
            app.ControlGrid.RowHeight = [repmat({28}, 1, 9), {34}, {'1x'}];

            addRowLabel(app, 1, 'Controller');
            app.ControllerDropDown = uidropdown(app.ControlGrid, ...
                'Items', {'FLC', 'PID', 'LUT', 'Open Loop'}, ...
                'ItemsData', {'fuzzy_cascade', 'pid_cascade', 'lut_cascade', 'open_loop'}, ...
                'Value', 'fuzzy_cascade');
            app.ControllerDropDown.Layout.Row = 1;
            app.ControllerDropDown.Layout.Column = 2;

            addRowLabel(app, 2, 'Plant');
            app.PlantDropDown = uidropdown(app.ControlGrid, ...
                'Items', {'Equation', 'Multibody'}, ...
                'ItemsData', {'linear', 'multibody'}, ...
                'Value', 'linear');
            app.PlantDropDown.Layout.Row = 2;
            app.PlantDropDown.Layout.Column = 2;

            app.StepAmplitudeField = addNumericRow(app, 3, 'Step (m)', 1.0, [-3 3]);
            app.StopTimeField = addNumericRow(app, 4, 'Stop time (s)', 20.0, [2 120]);
            app.CartMassField = addNumericRow(app, 5, 'Cart mass M (kg)', 1.0, [0.2 5.0]);
            app.RodMassField = addNumericRow(app, 6, 'Rod mass m (kg)', 0.5, [0.1 2.5]);
            app.RodLengthField = addNumericRow(app, 7, 'Half-length l (m)', 0.5, [0.2 2.0]);
            app.PushForceField = addNumericRow(app, 8, 'Tip push @10s (N)', 0.0, [-5 5]);

            app.RunButton = uibutton(app.ControlGrid, 'push', ...
                'Text', 'Run Simulation', ...
                'ButtonPushedFcn', @(~, ~) app.runCurrent());
            app.RunButton.Layout.Row = 10;
            app.RunButton.Layout.Column = 1;

            app.ResetButton = uibutton(app.ControlGrid, 'push', ...
                'Text', 'Reset', ...
                'ButtonPushedFcn', @(~, ~) app.resetDefaults());
            app.ResetButton.Layout.Row = 10;
            app.ResetButton.Layout.Column = 2;

            app.StatusLabel = uilabel(app.ControlGrid, ...
                'Text', 'Ready.', ...
                'WordWrap', 'on', ...
                'VerticalAlignment', 'top');
            app.StatusLabel.Layout.Row = 11;
            app.StatusLabel.Layout.Column = [1 2];

            app.PlotGrid = uigridlayout(app.MainGrid, [3 1]);
            app.PlotGrid.Layout.Row = 1;
            app.PlotGrid.Layout.Column = 2;

            app.PositionAxes = uiaxes(app.PlotGrid);
            app.PositionAxes.Layout.Row = 1;
            ylabel(app.PositionAxes, 'Position (m)');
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

        function updatePlots(app, res)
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
