classdef AppTest < matlab.unittest.TestCase
    % Tests pendulum_app.mlapp at the repository root when it exists, and
    % otherwise a renamed copy of its source app/pendulum_app.m, which must
    % stay off the path because it defines the same class. Set the
    % environment variable PENDULUM_APP_SOURCE=dev to test the source even
    % when the .mlapp exists.

    properties
        AppClass
        App
    end

    methods (TestClassSetup)
        function chooseApp(tc)
            add_project_paths();
            root = fileparts(which('add_project_paths'));
            if isfile(fullfile(root, 'pendulum_app.mlapp')) && getenv('PENDULUM_APP_SOURCE') ~= "dev"
                tc.AppClass = "pendulum_app";
                return
            end
            folder = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            source = fileread(fullfile(root, 'app', 'pendulum_app.m'));
            writelines(regexprep(source, '\<pendulum_app\>', 'pendulum_app_dev'), ...
                fullfile(folder, 'pendulum_app_dev.m'));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(folder));
            tc.AppClass = "pendulum_app_dev";
        end
    end

    methods (TestMethodSetup)
        function launch(tc)
            tc.App = feval(tc.AppClass);
            tc.addTeardown(@() delete(tc.App));
        end
    end

    methods (Test)
        function startsWithReportValues(tc)
            app = tc.App;
            p = app_default_params();
            tc.verifyFalse(startsWith(app.StatusLabel.Text, 'Hata'), app.StatusLabel.Text);
            tc.verifyEqual(app.ControllerGroup.SelectedObject.Tag, char(p.controller));
            tc.verifyEqual(app.Inner1Spinner.Value, p.flc_inner_g0);
            tc.verifyEqual(app.Inner3Spinner.Value, p.flc_inner_h);
            tc.verifyEqual(app.Outer2Spinner.Value, p.flc_outer_g1);
            tc.verifyEqual(app.RefLimitSpinner.Value, p.ref_limit);
            tc.verifyEqual(app.CartMassSpinner.Value, p.M);
            tc.verifyEqual(app.RodLengthSpinner.Value, p.l);
            tc.verifyEqual(app.TargetSpinner.Value, p.step_amplitude);
            tc.verifyEqual(app.Theta0Spinner.Value, p.theta0);
            tc.verifyEqual(app.PushSpinner.Value, 2);
            tc.verifyEqual(app.PushDurationSpinner.Value, 0.2);
            tc.verifyEqual(app.CmpPIDInnerKpSpinner.Value, p.pid_inner_kp);
            tc.verifyEqual(app.CmpLUTPointsSpinner.Value, p.lut_points);
            tc.verifyEqual(app.ThemeSwitch.Value, 'Açık');
            tc.verifyEqual(string(app.UIFigure.Theme.BaseColorStyle), "light");
            tc.verifyTrue(endsWith(app.PoleLabel.Text, ': kararlı'), app.PoleLabel.Text);
            tc.verifyTrue(any(strcmp(app.ModelTable.Data(:, 2), '+4.427')));
            tc.verifyTrue(any(strcmp(app.ModelTable.Data(:, 2), '−4.427')));
        end

        function hasTheTabsAndFuzzyGraphics(tc)
            app = tc.App;
            tc.verifyEqual(string({app.MainTabGroup.Children.Title}), ...
                ["Deney" "Karşılaştırma" "Bulanık denetleyici" "Arama tablosu" "Dayanıklılık" "Model"]);
            tc.verifyNumElements(app.RuleGrid.Children, 36);
            tc.verifyNumElements(tc.activeRuleCells(), 1);
            % The strongest rule at rest is (Z, Z) -> Z, in the middle cell.
            tc.verifyEqual(tc.activeRuleCells().Layout.Row, 4);
            tc.verifyEqual(tc.activeRuleCells().Layout.Column, 4);
            % Rule (NL, NL) -> PL takes the last parula colour, as on the surface.
            cells = app.RuleGrid.Children;
            corner = cells(arrayfun(@(l) isequal([l.Layout.Row l.Layout.Column], [2 2]), cells));
            colors = parula(5);
            tc.verifyEqual(string(corner.Text), "PL");
            tc.verifyEqual(corner.BackgroundColor, colors(5, :), 'AbsTol', 1e-12);
            tc.verifyMFCurves();
            tc.verifyEqual(app.MF1Axes.XLabel.String, 'error');
            app.FISDropDown.Value = 'outer';
            feval(app.FISDropDown.ValueChangedFcn, app.FISDropDown, []);
            tc.verifyEqual(app.MF1Axes.XLabel.String, 'position_error');
            tc.verifyMFCurves();
            tc.verifyNotEmpty(findobj(app.SurfaceAxes, 'Type', 'surface'));
            tc.verifyNotEmpty(findobj(app.InnerLUTAxes, 'Type', 'surface'));
        end

        function ruleTableShowsFiringRulesAndOutput(tc)
            app = tc.App;
            % At rest only (Z, Z) fires, with strength 1, and the command is 0.
            tc.verifyEqual(tc.ruleText(4, 4), "Z" + newline + "1.00");
            tc.verifyEqual(tc.ruleText(4, 1), "Z" + newline + "1.00");
            tc.verifyEqual(tc.ruleText(1, 4), "Z" + newline + "1.00");
            tc.verifyEqual(tc.ruleText(2, 1), "NL");
            tc.verifyEqual(tc.ruleText(1, 1), "e \ de" + newline + "u = 0.00 N");
            tc.verifyEqual(tc.firingCount(), 1);

            app.MainTabGroup.SelectedTab = app.FuzzyTab;
            feval(app.MainTabGroup.SelectionChangedFcn, app.MainTabGroup, []);
            tc.press(app.RunButton);
            pause(0.5);
            tc.press(app.PushRightButton);
            pause(0.4);
            tc.press(app.RunButton);
            % During the push several rules fire, each shown with its strength,
            % and the corner shows the force the inner loop commands.
            tc.verifyGreaterThan(tc.firingCount(), 1);
            tc.verifyNumElements(tc.activeRuleCells(), 1);
            u = sscanf(extractAfter(tc.ruleText(1, 1), "u = "), '%f');
            tc.verifyNotEqual(u, 0);

            app.FISDropDown.Value = 'outer';
            feval(app.FISDropDown.ValueChangedFcn, app.FISDropDown, []);
            tc.verifyTrue(startsWith(tc.ruleText(1, 1), "e_x \ de_x" + newline + "θref = "), tc.ruleText(1, 1));
            tc.verifyTrue(endsWith(tc.ruleText(1, 1), " rad"), tc.ruleText(1, 1));
        end

        function themeSwitchChangesTheFigureTheme(tc)
            app = tc.App;
            app.ThemeSwitch.Value = 'Koyu';
            feval(app.ThemeSwitch.ValueChangedFcn, app.ThemeSwitch, []);
            tc.verifyEqual(string(app.UIFigure.Theme.BaseColorStyle), "dark");
            tc.verifyFalse(startsWith(app.StatusLabel.Text, 'Hata'), app.StatusLabel.Text);
            app.ThemeSwitch.Value = 'Açık';
            feval(app.ThemeSwitch.ValueChangedFcn, app.ThemeSwitch, []);
            tc.verifyEqual(string(app.UIFigure.Theme.BaseColorStyle), "light");
        end

        function parametersFollowTheController(tc)
            app = tc.App;
            p = app_default_params();
            tc.select(app.PIDToggle);
            tc.verifyEqual(app.Inner1Label.Text, 'Kp');
            tc.verifyEqual(app.Inner1Spinner.Value, p.pid_inner_kp);
            tc.verifyEqual(app.Outer3Spinner.Value, p.pid_outer_kd);
            tc.verifyFalse(logical(app.LutPointsSpinner.Visible));

            s = app.Inner1Spinner;
            s.Value = 50;
            feval(s.ValueChangedFcn, s, struct('Source', s, 'Value', 50));
            tc.select(app.LUTToggle);
            tc.verifyTrue(startsWith(app.Inner1Label.Text, 'g0'));
            tc.verifyEqual(app.Inner3Spinner.Value, p.lut_inner_h);
            tc.verifyTrue(logical(app.LutPointsSpinner.Visible));
            tc.select(app.PIDToggle);
            tc.verifyEqual(app.Inner1Spinner.Value, 50);

            tc.press(app.GainDefaultsButton);
            tc.verifyEqual(app.Inner1Spinner.Value, p.pid_inner_kp);
        end

        function pulseClickMovesTheCart(tc)
            app = tc.App;
            % With no target step the cart rests at 0 until the pulse.
            app.TargetSpinner.Value = 0;
            feval(app.TargetSpinner.ValueChangedFcn, app.TargetSpinner, struct('Source', app.TargetSpinner));
            tc.press(app.RunButton);
            tc.verifyEqual(app.RunButton.Text, 'Duraklat');
            tc.verifyNotEmpty(timerfindall('Tag', 'PendulumLiveTimer'));
            pause(0.5);
            tc.verifyEqual(tc.cartPosition(), 0, 'AbsTol', 1e-9);
            tc.press(app.PushRightButton);
            pause(1);
            tc.press(app.RunButton);
            tc.verifyEqual(app.RunButton.Text, 'Çalıştır');
            tc.verifyEmpty(timerfindall('Tag', 'PendulumLiveTimer'));
            tc.verifyFalse(startsWith(app.StatusLabel.Text, 'Hata'), app.StatusLabel.Text);
            tc.verifyGreaterThan(abs(tc.cartPosition()), 1e-4);
            tc.verifyTrue(startsWith(app.StatusLabel.Text, 't '), app.StatusLabel.Text);
            tc.verifyGreaterThan(numel(findobj(app.PosAxes, 'DisplayName', 'x').XData), 5);
            tc.verifyNumElements(tc.activeRuleCells(), 1);

            % A paused run keeps its time; Baştan al starts over at t = 0.
            t = str2double(regexp(app.StatusLabel.Text, '^t ([\d.]+) s', 'tokens', 'once'));
            tc.verifyGreaterThan(t, 0.5);
            tc.press(app.RestartButton);
            tc.verifyEqual(app.RunButton.Text, 'Çalıştır');
            tc.verifyTrue(startsWith(app.StatusLabel.Text, 't 0.00 s'), app.StatusLabel.Text);
            tc.verifyEqual(tc.cartPosition(), 0, 'AbsTol', 1e-12);
        end

        function liveTimerEndsWithTheApp(tc)
            tc.press(tc.App.RunButton);
            pause(0.3);
            delete(tc.App);
            pause(0.3);
            tc.verifyEmpty(timerfindall('Tag', 'PendulumLiveTimer'));
        end

        function pushWhilePausedAsksToRun(tc)
            app = tc.App;
            tc.press(app.PushLeftButton);
            tc.verifyTrue(contains(app.StatusLabel.Text, 'Çalıştır'), app.StatusLabel.Text);
            tc.verifyEmpty(timerfindall('Tag', 'PendulumLiveTimer'));
        end

        function compareUsesTheComparisonGains(tc)
            app = tc.App;
            app.CmpLUTInnerHSpinner.Value = 2;
            tc.press(app.CompareButton);
            tc.verifyFalse(startsWith(app.StatusLabel.Text, 'Hata'), app.StatusLabel.Text);
            T = app.CompareTable.Data;
            tc.verifySize(T, [4 8]);
            tc.verifyEqual(T(:, 1)', {'Kontrolsüz', 'PID', 'FLC', 'LUT'});
            tc.verifyTrue(startsWith(T{1, 8}, 'Kararsız'), T{1, 8});
            tc.verifyEqual(str2double(T{2, 4}), 4.62, 'AbsTol', 0.01);
            tc.verifyEqual(str2double(T{3, 4}), 6.09, 'AbsTol', 0.01);
            tc.verifyNotEqual(T(4, 2:4), T(3, 2:4));
            tc.verifyNumElements(findobj(app.ComparePosAxes, 'Type', 'line'), 4);
            tc.verifyNotEmpty(findobj(app.OpenLoopPositionAxes, 'Type', 'line'));

            tc.press(app.CmpLUTDefaultsButton);
            tc.verifyEqual(app.CmpLUTInnerHSpinner.Value, app_default_params().lut_inner_h);
        end
    end

    methods
        function press(~, button)
            feval(button.ButtonPushedFcn, button, struct('Source', button));
        end

        function select(tc, toggle)
            toggle.Value = true;
            group = tc.App.ControllerGroup;
            feval(group.SelectionChangedFcn, group, struct('NewValue', toggle));
        end

        function verifyMFCurves(tc)
            % fis_mf_plot draws five sets per variable plus a two-point
            % marker line on each input.
            for ax = [tc.App.MF1Axes tc.App.MF2Axes tc.App.MF3Axes]
                curves = findobj(ax, 'Type', 'line');
                tc.verifyEqual(nnz(arrayfun(@(c) numel(c.XData) > 2, curves)), 5);
            end
        end

        function s = ruleText(tc, row, col)
            cells = tc.App.RuleGrid.Children;
            c = cells(arrayfun(@(l) isequal([l.Layout.Row l.Layout.Column], [row col]), cells));
            s = join(string(c.Text), newline);
        end

        function n = firingCount(tc)
            n = 0;
            for r = 2:6
                for c = 2:6
                    n = n + contains(tc.ruleText(r, c), newline);
                end
            end
        end

        function c = activeRuleCells(tc)
            c = findobj(tc.App.RuleGrid, 'Type', 'uilabel', 'BackgroundColor', [0.85 0.1 0.1]);
        end

        function x = cartPosition(tc)
            % The cart is the top-level transform of the scene with the most
            % parts.
            t = findobj(tc.App.SceneAxes, '-depth', 1, 'Type', 'hgtransform');
            [~, k] = max(arrayfun(@(h) numel(h.Children), t));
            x = t(k).Matrix(1, 4);
        end
    end
end
