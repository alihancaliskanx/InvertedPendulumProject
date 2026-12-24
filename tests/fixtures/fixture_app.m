classdef fixture_app < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure            matlab.ui.Figure
        GridLayout          matlab.ui.container.GridLayout
        StatusLabel         matlab.ui.control.Label
        ResetButton         matlab.ui.control.Button
        AddButton           matlab.ui.control.Button
        ModeDropDown        matlab.ui.control.DropDown
        ModeDropDownLabel   matlab.ui.control.Label
        GainEditField       matlab.ui.control.NumericEditField
        GainEditFieldLabel  matlab.ui.control.Label
        TabGroup            matlab.ui.container.TabGroup
        TableTab            matlab.ui.container.Tab
        UITable             matlab.ui.control.Table
        PlotTab             matlab.ui.container.Tab
        UIAxes              matlab.ui.control.UIAxes
    end

    properties (Access = private)
        Count = 0 % Rows added to the table
    end

    methods (Access = private)

        function refreshStatus(app)
            app.StatusLabel.Text = sprintf('%s: %d rows, gain %g', ...
                app.ModeDropDown.Value, app.Count, app.GainEditField.Value);
        end
    end

    % Callbacks that handle component events
    methods (Access = private)

        % Code that executes after component creation
        function startupFcn(app, varargin)
            if ~isempty(varargin)
                app.UIFigure.Visible = varargin{1};
            end
            refreshStatus(app);
        end

        % Value changed function: GainEditField
        function GainEditFieldValueChanged(app, event)
            plot(app.UIAxes, 0:10, app.GainEditField.Value*(0:10));
            refreshStatus(app);
        end

        % Button pushed function: AddButton
        function AddButtonPushed(app, event)
            app.Count = app.Count + 1;
            app.UITable.Data = [app.UITable.Data; app.Count app.GainEditField.Value];
            refreshStatus(app);
        end

        % Button pushed function: ResetButton
        function ResetButtonPushed(app, event)
            app.Count = 0;
            app.UITable.Data = zeros(0, 2);
            refreshStatus(app);
        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Create UIFigure and hide until all components are created
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [100 100 480 360];
            app.UIFigure.Name = 'Fixture App';

            % Create GridLayout
            app.GridLayout = uigridlayout(app.UIFigure);
            app.GridLayout.ColumnWidth = {'1x', '1x'};
            app.GridLayout.RowHeight = {'1x', 22, 22, 22, 22};

            % Create TabGroup
            app.TabGroup = uitabgroup(app.GridLayout);
            app.TabGroup.Layout.Row = 1;
            app.TabGroup.Layout.Column = [1 2];

            % Create PlotTab
            app.PlotTab = uitab(app.TabGroup);
            app.PlotTab.Title = 'Plot';

            % Create UIAxes
            app.UIAxes = uiaxes(app.PlotTab);
            title(app.UIAxes, 'Response')
            xlabel(app.UIAxes, 'Input')
            ylabel(app.UIAxes, 'Output')
            zlabel(app.UIAxes, 'Z')
            app.UIAxes.Position = [10 10 420 180];

            % Create TableTab
            app.TableTab = uitab(app.TabGroup);
            app.TableTab.Title = 'Table';

            % Create UITable
            app.UITable = uitable(app.TableTab);
            app.UITable.ColumnName = {'Run'; 'Gain'};
            app.UITable.RowName = {};
            app.UITable.Position = [10 10 420 180];

            % Create GainEditFieldLabel
            app.GainEditFieldLabel = uilabel(app.GridLayout);
            app.GainEditFieldLabel.HorizontalAlignment = 'right';
            app.GainEditFieldLabel.Layout.Row = 2;
            app.GainEditFieldLabel.Layout.Column = 1;
            app.GainEditFieldLabel.Text = 'Gain';

            % Create GainEditField
            app.GainEditField = uieditfield(app.GridLayout, 'numeric');
            app.GainEditField.Limits = [0 10];
            app.GainEditField.ValueChangedFcn = createCallbackFcn(app, @GainEditFieldValueChanged, true);
            app.GainEditField.Layout.Row = 2;
            app.GainEditField.Layout.Column = 2;
            app.GainEditField.Value = 1;

            % Create ModeDropDownLabel
            app.ModeDropDownLabel = uilabel(app.GridLayout);
            app.ModeDropDownLabel.HorizontalAlignment = 'right';
            app.ModeDropDownLabel.Layout.Row = 3;
            app.ModeDropDownLabel.Layout.Column = 1;
            app.ModeDropDownLabel.Text = 'Mode';

            % Create ModeDropDown
            app.ModeDropDown = uidropdown(app.GridLayout);
            app.ModeDropDown.Items = {'Linear', 'Quadratic'};
            app.ModeDropDown.Layout.Row = 3;
            app.ModeDropDown.Layout.Column = 2;
            app.ModeDropDown.Value = 'Linear';

            % Create AddButton
            app.AddButton = uibutton(app.GridLayout, 'push');
            app.AddButton.ButtonPushedFcn = createCallbackFcn(app, @AddButtonPushed, true);
            app.AddButton.Layout.Row = 4;
            app.AddButton.Layout.Column = 1;
            app.AddButton.Text = 'Add';

            % Create ResetButton
            app.ResetButton = uibutton(app.GridLayout, 'push');
            app.ResetButton.ButtonPushedFcn = createCallbackFcn(app, @ResetButtonPushed, true);
            app.ResetButton.Layout.Row = 4;
            app.ResetButton.Layout.Column = 2;
            app.ResetButton.Text = 'Reset';

            % Create StatusLabel
            app.StatusLabel = uilabel(app.GridLayout);
            app.StatusLabel.Layout.Row = 5;
            app.StatusLabel.Layout.Column = [1 2];
            app.StatusLabel.Text = 'Ready';

            % Show the figure after all components are created
            app.UIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = fixture_app(varargin)

            % Create UIFigure and components
            createComponents(app)

            % Register the app with App Designer
            registerApp(app, app.UIFigure)

            % Execute the startup function
            runStartupFcn(app, @(app)startupFcn(app, varargin{:}))

            if nargout == 0
                clear app
            end
        end

        % Code that executes before app deletion
        function delete(app)

            % Delete UIFigure when app is deleted
            delete(app.UIFigure)
        end
    end
end
