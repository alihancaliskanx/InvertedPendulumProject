classdef pendulum_app < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure                matlab.ui.Figure
        RootGrid                matlab.ui.container.GridLayout
        TitleGrid               matlab.ui.container.GridLayout
        TitleLabel              matlab.ui.control.Label
        ControllerGroup         matlab.ui.container.ButtonGroup
        PIDToggle               matlab.ui.control.ToggleButton
        FLCToggle               matlab.ui.control.ToggleButton
        LUTToggle               matlab.ui.control.ToggleButton
        ThemeGrid               matlab.ui.container.GridLayout
        ThemeSwitch             matlab.ui.control.Switch
        MainTabGroup            matlab.ui.container.TabGroup
        ExperimentTab           matlab.ui.container.Tab
        ExperimentGrid          matlab.ui.container.GridLayout
        SceneAxes               matlab.ui.control.UIAxes
        ControlGrid             matlab.ui.container.GridLayout
        RunButton               matlab.ui.control.Button
        RestartButton           matlab.ui.control.Button
        TargetLabel             matlab.ui.control.Label
        TargetSpinner           matlab.ui.control.Spinner
        Theta0Label             matlab.ui.control.Label
        Theta0Spinner           matlab.ui.control.Spinner
        PushLabel               matlab.ui.control.Label
        PushSpinner             matlab.ui.control.Spinner
        PushDurationLabel       matlab.ui.control.Label
        PushDurationSpinner     matlab.ui.control.Spinner
        PushLeftButton          matlab.ui.control.Button
        PushRightButton         matlab.ui.control.Button
        ViewDropDown            matlab.ui.control.DropDown
        OpenSimulinkButton      matlab.ui.control.Button
        PlotGrid                matlab.ui.container.GridLayout
        PosAxes                 matlab.ui.control.UIAxes
        AngleAxes               matlab.ui.control.UIAxes
        ForceAxes               matlab.ui.control.UIAxes
        StatusLabel             matlab.ui.control.Label
        ParamPanel              matlab.ui.container.Panel
        ParamGrid               matlab.ui.container.GridLayout
        InnerPanel              matlab.ui.container.Panel
        InnerGrid               matlab.ui.container.GridLayout
        OuterPanel              matlab.ui.container.Panel
        OuterGrid               matlab.ui.container.GridLayout
        Inner1Label             matlab.ui.control.Label
        Inner1Spinner           matlab.ui.control.Spinner
        Inner2Label             matlab.ui.control.Label
        Inner2Spinner           matlab.ui.control.Spinner
        Inner3Label             matlab.ui.control.Label
        Inner3Spinner           matlab.ui.control.Spinner
        Outer1Label             matlab.ui.control.Label
        Outer1Spinner           matlab.ui.control.Spinner
        Outer2Label             matlab.ui.control.Label
        Outer2Spinner           matlab.ui.control.Spinner
        Outer3Label             matlab.ui.control.Label
        Outer3Spinner           matlab.ui.control.Spinner
        RefLimitLabel           matlab.ui.control.Label
        RefLimitSpinner         matlab.ui.control.Spinner
        LutPointsLabel          matlab.ui.control.Label
        LutPointsSpinner        matlab.ui.control.Spinner
        GainDefaultsButton      matlab.ui.control.Button
        SystemPanel             matlab.ui.container.Panel
        SystemGrid              matlab.ui.container.GridLayout
        CartMassLabel           matlab.ui.control.Label
        CartMassSpinner         matlab.ui.control.Spinner
        RodMassLabel            matlab.ui.control.Label
        RodMassSpinner          matlab.ui.control.Spinner
        RodLengthLabel          matlab.ui.control.Label
        RodLengthSpinner        matlab.ui.control.Spinner
        SystemDefaultsButton    matlab.ui.control.Button
        StabilityPanel          matlab.ui.container.Panel
        StabilityGrid           matlab.ui.container.GridLayout
        PoleLabel               matlab.ui.control.Label
        ThetaLimitLabel         matlab.ui.control.Label
        PushLimitLabel          matlab.ui.control.Label
        LimitsButton            matlab.ui.control.Button
        CompareTab              matlab.ui.container.Tab
        CompareGrid             matlab.ui.container.GridLayout
        CmpPIDPanel             matlab.ui.container.Panel
        CmpPIDGrid              matlab.ui.container.GridLayout
        CmpPIDInnerKpLabel      matlab.ui.control.Label
        CmpPIDInnerKpSpinner    matlab.ui.control.Spinner
        CmpPIDInnerKiLabel      matlab.ui.control.Label
        CmpPIDInnerKiSpinner    matlab.ui.control.Spinner
        CmpPIDInnerKdLabel      matlab.ui.control.Label
        CmpPIDInnerKdSpinner    matlab.ui.control.Spinner
        CmpPIDOuterKpLabel      matlab.ui.control.Label
        CmpPIDOuterKpSpinner    matlab.ui.control.Spinner
        CmpPIDOuterKiLabel      matlab.ui.control.Label
        CmpPIDOuterKiSpinner    matlab.ui.control.Spinner
        CmpPIDOuterKdLabel      matlab.ui.control.Label
        CmpPIDOuterKdSpinner    matlab.ui.control.Spinner
        CmpPIDNoteLabel         matlab.ui.control.Label
        CmpPIDDefaultsButton    matlab.ui.control.Button
        CmpFLCPanel             matlab.ui.container.Panel
        CmpFLCGrid              matlab.ui.container.GridLayout
        CmpFLCInnerG0Label      matlab.ui.control.Label
        CmpFLCInnerG0Spinner    matlab.ui.control.Spinner
        CmpFLCInnerG1Label      matlab.ui.control.Label
        CmpFLCInnerG1Spinner    matlab.ui.control.Spinner
        CmpFLCInnerHLabel       matlab.ui.control.Label
        CmpFLCInnerHSpinner     matlab.ui.control.Spinner
        CmpFLCOuterG0Label      matlab.ui.control.Label
        CmpFLCOuterG0Spinner    matlab.ui.control.Spinner
        CmpFLCOuterG1Label      matlab.ui.control.Label
        CmpFLCOuterG1Spinner    matlab.ui.control.Spinner
        CmpFLCOuterHLabel       matlab.ui.control.Label
        CmpFLCOuterHSpinner     matlab.ui.control.Spinner
        CmpFLCRefLimitLabel     matlab.ui.control.Label
        CmpFLCRefLimitSpinner   matlab.ui.control.Spinner
        CmpFLCDefaultsButton    matlab.ui.control.Button
        CmpLUTPanel             matlab.ui.container.Panel
        CmpLUTGrid              matlab.ui.container.GridLayout
        CmpLUTInnerG0Label      matlab.ui.control.Label
        CmpLUTInnerG0Spinner    matlab.ui.control.Spinner
        CmpLUTInnerG1Label      matlab.ui.control.Label
        CmpLUTInnerG1Spinner    matlab.ui.control.Spinner
        CmpLUTInnerHLabel       matlab.ui.control.Label
        CmpLUTInnerHSpinner     matlab.ui.control.Spinner
        CmpLUTOuterG0Label      matlab.ui.control.Label
        CmpLUTOuterG0Spinner    matlab.ui.control.Spinner
        CmpLUTOuterG1Label      matlab.ui.control.Label
        CmpLUTOuterG1Spinner    matlab.ui.control.Spinner
        CmpLUTOuterHLabel       matlab.ui.control.Label
        CmpLUTOuterHSpinner     matlab.ui.control.Spinner
        CmpLUTRefLimitLabel     matlab.ui.control.Label
        CmpLUTRefLimitSpinner   matlab.ui.control.Spinner
        CmpLUTPointsLabel       matlab.ui.control.Label
        CmpLUTPointsSpinner     matlab.ui.control.Spinner
        CmpLUTDefaultsButton    matlab.ui.control.Button
        CompareRunGrid          matlab.ui.container.GridLayout
        CompareButton           matlab.ui.control.Button
        CompareInfoLabel        matlab.ui.control.Label
        CompareTable            matlab.ui.control.Table
        ComparePosAxes          matlab.ui.control.UIAxes
        CompareAngleAxes        matlab.ui.control.UIAxes
        CompareForceAxes        matlab.ui.control.UIAxes
        FuzzyTab                matlab.ui.container.Tab
        FuzzyGrid               matlab.ui.container.GridLayout
        FISDropDown             matlab.ui.control.DropDown
        FISNoteLabel            matlab.ui.control.Label
        MF1Axes                 matlab.ui.control.UIAxes
        MF2Axes                 matlab.ui.control.UIAxes
        MF3Axes                 matlab.ui.control.UIAxes
        RuleGrid                matlab.ui.container.GridLayout
        SurfaceAxes             matlab.ui.control.UIAxes
        FLCInfoLabel            matlab.ui.control.Label
        LUTTab                  matlab.ui.container.Tab
        LUTGrid                 matlab.ui.container.GridLayout
        InnerLUTAxes            matlab.ui.control.UIAxes
        OuterLUTAxes            matlab.ui.control.UIAxes
        LUTStudyButton          matlab.ui.control.Button
        LUTStudyLabel           matlab.ui.control.Label
        LUTNoteLabel            matlab.ui.control.Label
        LUTStudyTable           matlab.ui.control.Table
        LUTStudyImage           matlab.ui.control.Image
        RobustnessTab           matlab.ui.container.Tab
        RobustnessGrid          matlab.ui.container.GridLayout
        RobustnessButton        matlab.ui.control.Button
        RobustnessInfoLabel     matlab.ui.control.Label
        RobustParamsLabel       matlab.ui.control.Label
        RobustPushLabel         matlab.ui.control.Label
        RobustParamsTable       matlab.ui.control.Table
        RobustPushTable         matlab.ui.control.Table
        PushResponseImage       matlab.ui.control.Image
        ModelTab                matlab.ui.container.Tab
        ModelGrid               matlab.ui.container.GridLayout
        OpenLoopPositionAxes    matlab.ui.control.UIAxes
        OpenLoopAngleAxes       matlab.ui.control.UIAxes
        ModelSideGrid           matlab.ui.container.GridLayout
        OpenLoopButton          matlab.ui.control.Button
        ModelTable              matlab.ui.control.Table
        ModelNoteLabel          matlab.ui.control.Label
    end

    properties (Access = private)
        Params                  % parameters of the Deney tab, as app_default_params
        FisInner                % Lecture 9 angle FIS
        FisOuter                % position FIS
        FisView = "inner"       % FIS shown on the fuzzy controller tab
        FisHandles = []         % fis_mf_plot and fis_surface_create handles of that FIS
        LastInputs = {[0 0], [0 0]}  % last scaled inner and outer FIS inputs
        RuleCells               % 6x6 labels of the rule table, headers in row and column 1
        RuleSets                % output set index of each rule, 5x5
        RuleNames               % short set names: rows, cols and outputs
        ActiveCell = []         % [row col] of the strongest rule shown in red
        ShownFiring = zeros(5)  % rule strengths shown in the rule table
        Scene = []              % cart_pole_3d_create handles
        Lines                   % traces of the Deney plots
        Live = []               % live_init / live_step state of the current run
        LiveTimer = []
        LiveClock
        History                 % signals logged since the run started
        MaxTheta = 0            % largest |angle| (rad) of the run
        PushForce = 0
        PushUntil = -Inf
        Stable = true           % last stability_info result
    end

    methods (Access = private)

        function s = gainSlots(~, controller)
            % Parameters behind the Inner1-3, Outer1-3 and RefLimit spinners
            % of the Parametreler panel, their labels and spinner steps.
            switch controller
                case "pid_cascade"
                    s.names = {'pid_inner_kp' 'pid_inner_ki' 'pid_inner_kd' 'pid_outer_kp' 'pid_outer_ki' 'pid_outer_kd' 'ref_limit'};
                    s.labels = {'Kp' 'Ki' 'Kd'};
                    s.steps = [1 1 0.1 0.01 0.001 0.01 0.01];
                case "fuzzy_cascade"
                    s.names = {'flc_inner_g0' 'flc_inner_g1' 'flc_inner_h' 'flc_outer_g0' 'flc_outer_g1' 'flc_outer_h' 'ref_limit'};
                    s.labels = {'g0 (e kazancı)' 'g1 (de kazancı)' 'h (çıkış kazancı)'};
                    s.steps = [0.1 0.01 0.1 0.01 0.01 0.01 0.01];
                otherwise
                    s.names = {'lut_inner_g0' 'lut_inner_g1' 'lut_inner_h' 'lut_outer_g0' 'lut_outer_g1' 'lut_outer_h' 'lut_ref_limit'};
                    s.labels = {'g0 (e kazancı)' 'g1 (de kazancı)' 'h (çıkış kazancı)'};
                    s.steps = [0.1 0.01 0.1 0.01 0.01 0.01 0.01];
            end
        end

        function slots = slotNames(~)
            slots = {'Inner1' 'Inner2' 'Inner3' 'Outer1' 'Outer2' 'Outer3' 'RefLimit'};
        end

        function name = selectedController(app)
            name = string(app.ControllerGroup.SelectedObject.Tag);
        end

        function p = readParams(app)
            p = app.Params;
            p.controller = selectedController(app);
        end

        function p = readCompareParams(app)
            % System and target of the Deney tab with the gains of the
            % comparison panels, whose spinners are tagged with their parameter.
            p = readParams(app);
            for s = findobj(app.CompareTab, 'Type', 'uispinner')'
                p.(s.Tag) = s.Value;
            end
        end

        function showGains(app)
            c = selectedController(app);
            s = gainSlots(app, c);
            slots = slotNames(app);
            for k = 1:7
                sp = app.([slots{k} 'Spinner']);
                sp.Step = s.steps(k);
                sp.Value = app.Params.(s.names{k});
            end
            for k = 1:6
                app.([slots{k} 'Label']).Text = s.labels{mod(k - 1, 3) + 1};
            end
            lut = c == "lut_cascade";
            set([app.LutPointsLabel app.LutPointsSpinner], 'Visible', lut);
            app.OuterGrid.RowHeight{5} = 24*lut;
            app.LutPointsSpinner.Value = app.Params.lut_points;
            app.CartMassSpinner.Value = app.Params.M;
            app.RodMassSpinner.Value = app.Params.m;
            app.RodLengthSpinner.Value = app.Params.l;
            app.TargetSpinner.Value = app.Params.step_amplitude;
            app.Theta0Spinner.Value = app.Params.theta0;
        end

        function name = paramName(app, spinner)
            k = find(strcmp(spinner.Tag, slotNames(app)));
            if isempty(k)
                name = spinner.Tag;
            else
                s = gainSlots(app, selectedController(app));
                name = s.names{k};
            end
        end

        function paramsChanged(app, names)
            % Running and paused runs take new gains, plant values and target
            % at once; a new LUT grid needs new tables, and a new initial
            % angle a new run when none is running.
            if any(strcmp(names, 'lut_points'))
                fresh = live_init(readParams(app));
                for f = ["t" "state" "u_act" "integral" "fallen"]
                    fresh.(f) = app.Live.(f);
                end
                app.Live = fresh;
                drawLutTables(app);
            end
            cfg = app_config(readParams(app));
            c = cfg.controller;
            app.Live.controller = c.name;
            app.Live.ctrl = struct('g0', c.g0, 'g1', c.g1, 'h', c.h);
            app.Live.ctrl_outer = c.outer;
            app.Live.pid = c.pid;
            app.Live.plant_prm = cfg.plant.prm;
            app.Live.ref_step = cfg.reference;
            if any(strcmp(names, 'theta0')) && isempty(app.LiveTimer)
                newRun(app);
            end
            if any(ismember(names, {'M', 'm', 'l'}))
                showModel(app, readParams(app));
            end
            if ~all(ismember(names, {'step_amplitude', 'theta0'}))
                updateStability(app);
                resetLimits(app);
            end
        end

        function name = controllerLabel(~, controller)
            names = dictionary(["open_loop" "pid_cascade" "fuzzy_cascade" "lut_cascade"], ...
                ["Kontrolsüz" "PID-PID" "FLC-FLC" "LUT-LUT"]);
            name = char(names(string(controller)));
        end

        function s = num(~, v, fmt)
            % Formatted number with a true minus sign; NaN shows as a dash.
            if isnan(v)
                s = '–';
            else
                s = strrep(sprintf(fmt, v), '-', '−');
            end
        end

        function setStatus(app, msg)
            app.StatusLabel.Text = msg;
        end

        function showError(app, err)
            app.StatusLabel.Text = ['Hata: ' err.message];
            uialert(app.UIFigure, err.message, 'Hata');
        end

        function updateStability(app)
            info = stability_info(readParams(app));
            app.Stable = info.stable;
            if info.stable
                word = 'kararlı';
            else
                word = 'kararsız';
            end
            app.PoleLabel.Text = sprintf('Baskın kutup %s 1/s: %s', num(app, info.dominant_pole, '%.2f'), word);
            applyTheme(app);
        end

        function resetLimits(app)
            app.ThetaLimitLabel.Text = 'Toparlanılan en büyük başlangıç açısı –';
            app.PushLimitLabel.Text = 'Toparlanılan en büyük itme (0.2 s) –';
        end

        function applyTheme(app)
            % The figure theme colours everything else; these are the only
            % explicit colours, each with a light and a dark variant where
            % the contrast needs one.
            style = app.UIFigure.Theme.BaseColorStyle;
            dark = style == "dark";
            set([app.PIDToggle app.FLCToggle app.LUTToggle], 'BackgroundColorMode', 'auto', 'FontColorMode', 'auto');
            selected = app.ControllerGroup.SelectedObject;
            switch selected.Tag
                case 'pid_cascade'
                    set(selected, 'BackgroundColor', [0 0.447 0.741], 'FontColor', [1 1 1]);
                case 'fuzzy_cascade'
                    set(selected, 'BackgroundColor', [0.851 0.325 0.098], 'FontColor', [1 1 1]);
                otherwise
                    set(selected, 'BackgroundColor', [0.929 0.694 0.125], 'FontColor', [0.15 0.15 0.15]);
            end
            colors = [0.180 0.490 0.196; 0.506 0.780 0.518; 0.702 0.149 0.118; 0.898 0.451 0.451];
            app.PoleLabel.FontColor = colors(1 + dark + 2*~app.Stable, :);
            if ~isempty(app.Scene)
                cart_pole_3d_theme(app.Scene, style);
            end
        end

        function createLines(app)
            ax = [app.PosAxes app.AngleAxes app.ForceAxes];
            for a = ax
                hold(a, 'on');
            end
            L.band = patch(ax(1), NaN, NaN, 'r', 'FaceAlpha', 0.15, 'EdgeColor', 'none', ...
                'HandleVisibility', 'off', 'Visible', 'off');
            % SeriesIndex 'none' draws in the theme's text colour: black in the
            % light theme as in the report figures, light grey in the dark one.
            L.pos_ref = plot(ax(1), NaN, NaN, '--', 'SeriesIndex', 'none', 'DisplayName', 'Hedef');
            L.pos = plot(ax(1), NaN, NaN, 'LineWidth', 1.2, 'DisplayName', 'x');
            L.ts = xline(ax(1), 0, ':', 'ts', 'HandleVisibility', 'off', 'Visible', 'off');
            L.ref = plot(ax(2), NaN, NaN, '--', 'SeriesIndex', 'none', 'DisplayName', 'θ referansı (dış döngü)');
            L.angle = plot(ax(2), NaN, NaN, 'LineWidth', 1.2, 'DisplayName', 'θ');
            L.u = plot(ax(3), NaN, NaN, 'LineWidth', 1.2, 'DisplayName', 'u');
            limit = sim_config("linear").actuator.limit;
            yline(ax(3), [-limit limit], ':', 'HandleVisibility', 'off');
            legend(ax(1), 'Location', 'southeast');
            legend(ax(2), 'Location', 'northeast');
            legend(ax(3), 'Location', 'northeast');
            app.Lines = L;
        end

        function setSeries(app)
            % Report colours: PID series 1, FLC series 2, LUT series 3.
            k = find(["pid_cascade" "fuzzy_cascade" "lut_cascade"] == selectedController(app));
            L = app.Lines;
            set([L.band L.pos L.angle L.u], 'SeriesIndex', k);
        end

        function newRun(app)
            % Fresh live run at t = 0 from the initial angle, shown but not
            % started.
            p = readParams(app);
            app.Live = live_init(p);
            app.PushUntil = -Inf;
            app.MaxTheta = abs(app.Live.state(3));
            app.History = struct('t', 0, 'pos', app.Live.state(1), 'pos_ref', 0, ...
                'angle', app.Live.state(3), 'ref', 0, 'u', 0);
            app.Scene = cart_pole_3d_create(app.SceneAxes, p.l, 'TrackLimit', app.Live.mon.track_limit);
            cart_pole_3d_theme(app.Scene, app.UIFigure.Theme.BaseColorStyle);
            cart_pole_3d_camera(app.Scene, app.ViewDropDown.Value);
            set([app.Lines.band app.Lines.ts], 'Visible', 'off');
            setTitle(app, 'Araba konumu');
            updatePlots(app);
            showState(app, [0 app.Live.state(1) app.Live.state(3) 0 0 0]);
        end

        function startRun(app)
            if app.Live.fallen
                newRun(app);
            end
            app.LiveClock = tic;
            app.LiveTimer = timer('ExecutionMode', 'fixedRate', 'Period', 0.04, 'BusyMode', 'drop', ...
                'Tag', 'PendulumLiveTimer', 'TimerFcn', @(src, ~) liveTick(app, src));
            app.RunButton.Text = 'Duraklat';
            start(app.LiveTimer);
        end

        function pauseRun(app)
            if ~isempty(app.LiveTimer) && isvalid(app.LiveTimer)
                stop(app.LiveTimer);
                delete(app.LiveTimer);
            end
            app.LiveTimer = [];
            app.RunButton.Text = 'Çalıştır';
        end

        function liveTick(app, src)
            % The timer can outlive an app deleted without closing its window.
            if ~isvalid(app)
                stop(src);
                delete(src);
                return
            end
            try
                % Frames are long when drawing is slow; the cap keeps a stall
                % from turning into one large step.
                dt = min(toc(app.LiveClock), 0.25);
                app.LiveClock = tic;
                % A pulse ending inside this frame is cut at its end time.
                force = app.PushForce*(app.Live.t < app.PushUntil);
                rest = app.PushUntil - app.Live.t;
                if rest > 1e-6 && dt - rest > 1e-6
                    app.Live = live_step(app.Live, app.PushForce, rest);
                    dt = dt - rest;
                    force = 0;
                end
                [app.Live, out] = live_step(app.Live, force, dt);
                H = app.History;
                H.t(end+1) = out.t;
                H.pos(end+1) = out.state(1);
                H.pos_ref(end+1) = out.pos_ref;
                H.angle(end+1) = out.state(3);
                H.ref(end+1) = out.ref;
                H.u(end+1) = out.u_act;
                app.History = H;
                app.MaxTheta = max(app.MaxTheta, abs(out.state(3)));
                updatePlots(app);
                updateMetrics(app);
                showState(app, [out.t out.state(1) out.state(3) out.u_act out.pos_ref out.ref]);
                if app.MainTabGroup.SelectedTab == app.FuzzyTab
                    showOperatingPoint(app, out.inner_in, out.outer_in);
                else
                    app.LastInputs = {out.inner_in, out.outer_in};
                end
                if out.fallen
                    pauseRun(app);
                    setStatus(app, sprintf(['t = %.2f s: çubuk düştü veya araba ray sonuna ulaştı. ' ...
                        'Çalıştır yeni bir deney başlatır.'], out.t));
                end
                drawnow limitrate
            catch err
                pauseRun(app);
                showError(app, err);
            end
        end

        function updatePlots(app)
            H = app.History;
            L = app.Lines;
            set(L.pos, 'XData', H.t, 'YData', H.pos);
            set(L.pos_ref, 'XData', H.t, 'YData', H.pos_ref);
            set(L.angle, 'XData', H.t, 'YData', H.angle);
            set(L.ref, 'XData', H.t, 'YData', H.ref);
            set(L.u, 'XData', H.t, 'YData', H.u);
            % Each XLim set redraws the axes even when unchanged, so the time
            % axis grows in 10 s steps.
            x_end = 10*max(1, ceil(H.t(end)/10));
            if app.PosAxes.XLim(2) ~= x_end
                set([app.PosAxes app.AngleAxes app.ForceAxes], 'XLim', [0 x_end]);
            end
        end

        function updateMetrics(app)
            % Once the run is long enough for step_metrics to report a settling
            % time, the 2 % band, ts and the step metrics are shown on x(t).
            H = app.History;
            L = app.Lines;
            ts = NaN;
            if ~app.Live.fallen && any(H.pos_ref ~= 0)
                m = step_metrics(H.t, H.pos, H.pos_ref, false);
                ts = m.settling_time;
            end
            if isnan(ts)
                set([L.band L.ts], 'Visible', 'off');
                setTitle(app, 'Araba konumu');
                return
            end
            if H.pos_ref(1) ~= 0
                k0 = 1;
            else
                k0 = find(H.pos_ref ~= 0, 1);
            end
            yf = H.pos(end);
            band = 0.02*abs(yf - H.pos(k0));
            set(L.band, 'XData', H.t([k0 end end k0]), 'YData', yf + band*[-1 -1 1 1], 'Visible', 'on');
            set(L.ts, 'Value', H.t(k0) + ts, 'Visible', 'on');
            setTitle(app, sprintf('%%OS %s   tr %s s   ts %s s   ess %s m', num(app, m.overshoot, '%.2f'), ...
                num(app, m.rise_time, '%.2f'), num(app, ts, '%.2f'), num(app, m.ess, '%.1e')));
        end

        function setTitle(app, text)
            % Redrawing an unchanged title on every frame is not free.
            if ~strcmp(app.PosAxes.Title.String, text)
                title(app.PosAxes, text);
            end
        end

        function showState(app, pose)
            % pose = [t pos angle force target ref_angle]
            cart_pole_3d_update(app.Scene, pose(2), pose(3), 'Target', pose(5), 'Ref', pose(6));
            app.StatusLabel.Text = sprintf('t %s s   x %s m   θ %s rad   F %s N   en büyük |θ| %s rad', ...
                num(app, pose(1), '%.2f'), num(app, pose(2), '%.3f'), num(app, pose(3), '%.3f'), ...
                num(app, pose(4), '%.2f'), num(app, app.MaxTheta, '%.3f'));
        end

        function startPush(app, direction)
            if isempty(app.LiveTimer)
                setStatus(app, 'İtme çalışan deneye uygulanır: önce Çalıştır.');
                return
            end
            app.PushForce = direction*app.PushSpinner.Value;
            app.PushUntil = app.Live.t + app.PushDurationSpinner.Value;
        end

        function showFis(app)
            if app.FisView == "inner"
                fis = app.FisInner;
                app.FISNoteLabel.Text = 'Ders 9 açı FIS (linear_angle). Kural tablosu: satır e, sütun de, hücre kuvvet kümesi. Dikey çizgiler anlık girişler.';
            else
                fis = app.FisOuter;
                app.FISNoteLabel.Text = 'Konum FIS (linear_position). Kural tablosu: satır e_x, sütun de_x, hücre açı referansı kümesi. Dikey çizgiler anlık girişler.';
            end
            % Short set names as in the report's rule table. Each rule cell is
            % filled with the parula colour of its output set, the colours of
            % the gensurf surface beside it.
            long = ["neglarge" "negsmall" "zero" "possmall" "poslarge"];
            short = ["NL" "NS" "Z" "PS" "PL"];
            [G, rows, cols] = fis_rule_grid(fis);
            out = [fis.Outputs(1).MembershipFunctions.Name];
            [~, app.RuleSets] = ismember(G, out);
            app.RuleNames = struct('rows', replace(rows, long, short), 'cols', replace(cols, long, short), ...
                'out', replace(out, long, short));
            c = app.RuleCells;
            if app.FisView == "inner"
                c(1, 1).Text = 'e \ de';
            else
                c(1, 1).Text = 'e_x \ de_x';
            end
            for k = 1:numel(cols)
                c(1, k + 1).Text = app.RuleNames.cols(k);
            end
            for k = 1:numel(rows)
                c(k + 1, 1).Text = app.RuleNames.rows(k);
            end
            set([c(1, :) c(2:end, 1)'], 'FontColorMode', 'auto');
            for r = 1:numel(rows)
                for k = 1:numel(cols)
                    paintRule(app, [r k]);
                end
            end
            app.ActiveCell = [];
            app.ShownFiring = zeros(size(app.RuleSets));
            app.FisHandles = struct('fis', fis, ...
                'mf', fis_mf_plot([app.MF1Axes app.MF2Axes app.MF3Axes], fis), ...
                'surface', fis_surface_create(app.SurfaceAxes, fis));
            showOperatingPoint(app, app.LastInputs{:});
        end

        function showOperatingPoint(app, xi, xo)
            app.LastInputs = {xi, xo};
            h = app.FisHandles;
            p = app.Params;
            gains = "flc_";
            limit = p.ref_limit;
            if selectedController(app) == "lut_cascade"
                gains = "lut_";
                limit = p.lut_ref_limit;
            end
            if app.FisView == "inner"
                x = xi;
                names = {'g0·e' 'g1·de' 'e' 'de'};
            else
                x = xo;
                names = {'g0·e_x' 'g1·de_x' 'e_x' 'de_x'};
            end
            x = min(max(x, h.surface.range(:, 1)'), h.surface.range(:, 2)');
            [cell, w] = fis_active_cell(h.fis, x);
            % The corner shows the command the loop applies: the FIS output
            % times h, and for the outer loop clipped to the reference limit.
            % Adding 0 turns a rounded -0 into 0, so it does not print as -0.00.
            y = evalfis(h.fis, x);
            if app.FisView == "inner"
                corner = "e \ de" + newline + "u = " + num(app, round(p.(gains + "inner_h")*y, 2) + 0, '%.2f') + " N";
            else
                ref = min(max(p.(gains + "outer_h")*y, -limit), limit);
                corner = "e_x \ de_x" + newline + "θref = " + num(app, round(ref, 3) + 0, '%.3f') + " rad";
            end
            setRuleText(app, app.RuleCells(1, 1), corner);
            % Headers show the membership degree of the input in each set.
            for i = 1:2
                sets = h.fis.Inputs(i).MembershipFunctions;
                for k = 1:numel(sets)
                    if i == 1
                        label = app.RuleCells(k + 1, 1);
                        name = app.RuleNames.rows(k);
                    else
                        label = app.RuleCells(1, k + 1);
                        name = app.RuleNames.cols(k);
                    end
                    mu = evalmf(sets(k), x(i));
                    if mu > 0.005
                        setRuleText(app, label, name + newline + sprintf('%.2f', mu));
                        label.FontColor = [0.85 0.1 0.1];
                    elseif ~strcmp(label.Text, name)
                        label.Text = name;
                        label.FontColorMode = 'auto';
                    end
                end
            end
            % Only rules that fire now or fired in the last frame are repainted.
            changed = (w > 0.005) | (app.ShownFiring > 0.005);
            changed(cell(1), cell(2)) = true;
            if ~isempty(app.ActiveCell)
                changed(app.ActiveCell(1), app.ActiveCell(2)) = true;
            end
            [rows, cols] = find(changed);
            for k = 1:numel(rows)
                paintRule(app, [rows(k) cols(k)], w(rows(k), cols(k)), isequal([rows(k) cols(k)], cell));
            end
            app.ShownFiring = w;
            app.ActiveCell = cell;
            fis_surface_update(h.surface, x);
            fis_mf_update(h.mf, x);
            n = app.RuleNames;
            txt = sprintf('%s = %s, %s = %s; en güçlü kural: %s %s, %s %s → %s.', names{1}, num(app, x(1), '%.3f'), ...
                names{2}, num(app, x(2), '%.3f'), names{3}, n.rows(cell(1)), names{4}, n.cols(cell(2)), ...
                n.out(app.RuleSets(cell(1), cell(2))));
            if selectedController(app) == "pid_cascade"
                txt = [txt ' PID-PID kural tabanını kullanmaz: işaretler, durumun FLC ölçekleme kazançlarıyla kural tabanındaki yerini gösterir.'];
            end
            app.FLCInfoLabel.Text = txt;
        end

        function createRuleCells(app)
            % Header labels keep the theme colours; rule cells get theirs in
            % paintRule.
            cells = gobjects(6, 6);
            for r = 1:6
                for c = 1:6
                    cells(r, c) = uilabel(app.RuleGrid, 'HorizontalAlignment', 'center', ...
                        'FontSize', 15, 'FontWeight', 'bold');
                    cells(r, c).Layout.Row = r;
                    cells(r, c).Layout.Column = c;
                end
            end
            % The corner also shows the applied command, which needs more room.
            set(cells(1, 1), 'FontSize', 12, 'WordWrap', 'on');
            app.RuleCells = cells;
        end

        function paintRule(app, rc, w, strongest)
            % Each rule is filled with the parula colour of its output set, the
            % colours of the surface. A firing rule shows its strength and is
            % tinted towards red by it; the strongest rule is red.
            if nargin < 3
                w = 0;
                strongest = false;
            end
            k = app.RuleSets(rc(1), rc(2));
            colors = parula(numel(app.RuleNames.out));
            red = [0.85 0.1 0.1];
            fill = colors(k, :);
            text = app.RuleNames.out(k);
            if w > 0.005
                text = text + newline + sprintf('%.2f', w);
                fill = (1 - 0.6*w)*fill + 0.6*w*red;
            end
            if strongest
                fill = red;
            end
            % White text on the blue sets and on strong red, dark text otherwise.
            if strongest || k <= 2 || w > 0.5
                ink = [1 1 1];
            else
                ink = [0.1 0.1 0.1];
            end
            set(app.RuleCells(rc(1) + 1, rc(2) + 1), 'Text', text, 'BackgroundColor', fill, 'FontColor', ink);
        end

        function setRuleText(~, label, text)
            % Setting Text redraws the label, so it is only set on a change.
            if ~strcmp(join(string(label.Text), newline), text)
                label.Text = text;
            end
        end

        function showModel(app, p)
            cfg = app_config(p);
            prm = cfg.plant.prm;
            ev = eig(linear_pendulum_linearization(prm));
            [~, order] = sortrows([abs(ev) -real(ev)]);
            ev = real(ev(order));
            app.ModelTable.Data = {
                'λ1 (rad/s)' num(app, ev(1), '%.3f')
                'λ2 (rad/s)' num(app, ev(2), '%.3f')
                'λ3 (rad/s)' num(app, ev(3), '%+.3f')
                'λ4 (rad/s)' num(app, ev(4), '%+.3f')
                'z = √(3g/(4l)) (rad/s)' num(app, sqrt(3*prm(4)/(4*prm(3))), '%.3f')
                'M, m, l' sprintf('%g kg, %g kg, %g m', prm(1:3))};
        end

        function showOpenLoop(app, r, p)
            ax = [app.OpenLoopPositionAxes app.OpenLoopAngleAxes];
            for a = ax
                cla(a);
                hold(a, 'on');
            end
            plot(ax(1), r.t, r.pos, 'DisplayName', 'Araba konumu');
            xline(ax(1), p.step_time, '--', sprintf('%g N kuvvet basamağı', p.step_amplitude), 'HandleVisibility', 'off');
            plot(ax(2), r.t, r.angle, 'DisplayName', 'Çubuk açısı');
            legend(ax(1), 'Location', 'northwest');
            legend(ax(2), 'Location', 'northwest');
        end

        function drawLut(app, ax, fis, name)
            n = app.Params.lut_points;
            t = build_fis_table(fis, n);
            surf(ax, t.bp1, t.bp2, t.table', 'EdgeAlpha', min(1, 8/n));
            xlabel(ax, fis.Inputs(1).Name, 'Interpreter', 'none');
            ylabel(ax, fis.Inputs(2).Name, 'Interpreter', 'none');
            zlabel(ax, fis.Outputs(1).Name, 'Interpreter', 'none');
            title(ax, sprintf('%s, %d×%d ızgara', name, n, n));
            axis(ax, 'tight');
            grid(ax, 'on');
        end

        function drawLutTables(app)
            drawLut(app, app.InnerLUTAxes, app.FisInner, 'İç döngü (açı) tablosu');
            drawLut(app, app.OuterLUTAxes, app.FisOuter, 'Dış döngü (konum) tablosu');
        end

        function showLutStudy(app, T, png)
            data = cell(height(T), 6);
            for k = 1:height(T)
                data(k, :) = {sprintf('%d', T.Points(k)), num(app, T.MaxPosDiff_m(k), '%.4f'), ...
                    num(app, T.MaxForceDiff_N(k), '%.2f'), num(app, T.Overshoot_pct(k), '%.2f'), ...
                    num(app, T.SettlingTime_s(k), '%.2f'), num(app, T.Ess_m(k), '%.1e')};
            end
            app.LUTStudyTable.Data = data;
            if isfile(png)
                app.LUTStudyImage.ImageSource = png;
            end
        end

        function data = robustRows(app, T, a, b)
            % One row per scenario with columns a and b of each cascade, as in
            % the report's robustness tables.
            names = ["pid_cascade" "fuzzy_cascade" "lut_cascade"];
            scen = unique(T.Scenario, 'stable');
            data = cell(numel(scen), 7);
            for s = 1:numel(scen)
                data{s, 1} = char(scen(s));
                for k = 1:3
                    row = T(T.Scenario == scen(s) & T.Controller == names(k), :);
                    if row.Unstable
                        data(s, 2*k:2*k+1) = {'düşer', 'düşer'};
                    else
                        data(s, 2*k:2*k+1) = {num(app, row.(a), '%.2f'), num(app, row.(b), '%.2f')};
                    end
                end
            end
        end

        function showRobustness(app, P, D, png)
            app.RobustParamsTable.Data = robustRows(app, P, 'Overshoot_pct', 'SettlingTime_s');
            app.RobustPushTable.Data = robustRows(app, D, 'MaxDeviation_m', 'RecoveryTime_s');
            if isfile(png)
                app.PushResponseImage.ImageSource = png;
            end
        end

        function showComparison(app, T, runs)
            controllers = string(T.Controller);
            comments = replace(string(T.Comment), ...
                ["Fastest settling, lowest overshoot" "Fastest settling" "Lowest overshoot" ...
                "Unstable, leaves the track" "Unstable, rod falls" "Does not settle" "Stable"], ...
                ["En hızlı oturma, en düşük aşım" "En hızlı oturma" "En düşük aşım" ...
                "Kararsız, raydan çıkar" "Kararsız, çubuk düşer" "Oturmuyor" "Kararlı"]);
            labels = replace(controllers, "Uncontrolled", "Kontrolsüz");
            data = cell(height(T), 8);
            for k = 1:height(T)
                data(k, :) = {char(labels(k)), num(app, T.Overshoot_pct(k), '%.2f'), ...
                    num(app, T.RiseTime_s(k), '%.2f'), num(app, T.SettlingTime_s(k), '%.2f'), ...
                    num(app, T.Ess_m(k), '%.1e'), num(app, T.MaxForce_N(k), '%.2f'), ...
                    num(app, T.MaxAngle_rad(k), '%.3f'), char(comments(k))};
            end
            app.CompareTable.Data = data;

            % As in the report's comparison figures: reference dashed, PID,
            % FLC and LUT in series colours 1 to 3.
            axs = [app.ComparePosAxes app.CompareAngleAxes app.CompareForceAxes];
            for ax = axs
                cla(ax);
                hold(ax, 'on');
            end
            cascades = ["PID" "FLC" "LUT"];
            r = runs(controllers == "PID");
            plot(axs(1), r.t, r.pos_ref, '--', 'SeriesIndex', 'none', 'DisplayName', 'Referans');
            for s = 1:3
                r = runs(controllers == cascades(s));
                plot(axs(1), r.t, r.pos, 'SeriesIndex', s, 'DisplayName', cascades(s));
                plot(axs(2), r.t, r.angle, 'SeriesIndex', s, 'DisplayName', cascades(s));
                plot(axs(3), r.t, r.u_act, 'SeriesIndex', s, 'DisplayName', cascades(s));
            end
            legend(axs(1), 'Location', 'southeast');
            legend(axs(2), 'Location', 'northeast');
            legend(axs(3), 'Location', 'northeast');
            set(axs, 'XLim', [0 r.t(end)]);
        end
    end

    % Callbacks that handle component events
    methods (Access = private)

        % Code that executes after component creation
        function startupFcn(app)
            try
                add_project_paths();
                d = app_default_params();
                app.Params = d;
                for s = findobj(app.CompareTab, 'Type', 'uispinner')'
                    s.Value = d.(s.Tag);
                end
                cfg = app_config(d);
                app.FisInner = load_fis(cfg.controller.fis_inner);
                app.FisOuter = load_fis(cfg.controller.fis_outer);
                createLines(app);
                setSeries(app);
                showGains(app);
                newRun(app);
                createRuleCells(app);
                showFis(app);
                drawLutTables(app);
                showModel(app, d);
                updateStability(app);
                resetLimits(app);

                % Results written by export_results fill the study tabs until
                % the studies are run again from the app.
                root = fileparts(which('add_project_paths'));
                lut = fullfile(root, 'results', 'lut');
                if isfile(fullfile(lut, 'lut_resolution.csv'))
                    showLutStudy(app, readtable(fullfile(lut, 'lut_resolution.csv')), ...
                        fullfile(lut, 'lut_resolution.png'));
                end
                rob = fullfile(root, 'results', 'robustness');
                if isfile(fullfile(rob, 'robustness_params.csv')) && isfile(fullfile(rob, 'robustness_push.csv'))
                    showRobustness(app, readtable(fullfile(rob, 'robustness_params.csv'), 'TextType', 'string'), ...
                        readtable(fullfile(rob, 'robustness_push.csv'), 'TextType', 'string'), ...
                        fullfile(rob, 'push_response.png'));
                end
            catch err
                showError(app, err);
            end
        end

        % Close request function: UIFigure
        function UIFigureCloseRequest(app, event)
            pauseRun(app);
            delete(app)
        end

        % Selection changed function: ControllerGroup
        function ControllerGroupSelectionChanged(app, event)
            try
                showGains(app);
                setSeries(app);
                paramsChanged(app, {'controller'});
            catch err
                showError(app, err);
            end
        end

        % Selection changed function: MainTabGroup
        function MainTabGroupSelectionChanged(app, event)
            if app.MainTabGroup.SelectedTab == app.FuzzyTab
                showOperatingPoint(app, app.LastInputs{:});
            end
        end

        % Value changed function: ThemeSwitch
        function ThemeSwitchValueChanged(app, event)
            if strcmp(app.ThemeSwitch.Value, 'Koyu')
                app.UIFigure.Theme = 'dark';
            else
                app.UIFigure.Theme = 'light';
            end
            applyTheme(app);
        end

        % Button pushed function: RunButton
        function RunButtonPushed(app, event)
            try
                if isempty(app.LiveTimer)
                    startRun(app);
                else
                    pauseRun(app);
                end
            catch err
                pauseRun(app);
                showError(app, err);
            end
        end

        % Button pushed function: RestartButton
        function RestartButtonPushed(app, event)
            try
                running = ~isempty(app.LiveTimer);
                pauseRun(app);
                newRun(app);
                if running
                    startRun(app);
                end
            catch err
                pauseRun(app);
                showError(app, err);
            end
        end

        % Button pushed function: PushLeftButton
        function PushLeftButtonPushed(app, event)
            startPush(app, -1);
        end

        % Button pushed function: PushRightButton
        function PushRightButtonPushed(app, event)
            startPush(app, 1);
        end

        % Value changed function: ViewDropDown
        function ViewDropDownValueChanged(app, event)
            cart_pole_3d_camera(app.Scene, app.ViewDropDown.Value);
        end

        % Value changed function: parameter spinners
        function ParamSpinnerValueChanged(app, event)
            try
                name = paramName(app, event.Source);
                app.Params.(name) = event.Source.Value;
                paramsChanged(app, {name});
            catch err
                showError(app, err);
            end
        end

        % Button pushed function: GainDefaultsButton
        function GainDefaultsButtonPushed(app, event)
            try
                d = app_default_params();
                s = gainSlots(app, selectedController(app));
                names = s.names;
                if selectedController(app) == "lut_cascade"
                    names{end+1} = 'lut_points';
                end
                for k = 1:numel(names)
                    app.Params.(names{k}) = d.(names{k});
                end
                showGains(app);
                paramsChanged(app, names);
            catch err
                showError(app, err);
            end
        end

        % Button pushed function: SystemDefaultsButton
        function SystemDefaultsButtonPushed(app, event)
            try
                d = app_default_params();
                names = {'M', 'm', 'l'};
                for k = 1:3
                    app.Params.(names{k}) = d.(names{k});
                end
                showGains(app);
                paramsChanged(app, names);
            catch err
                showError(app, err);
            end
        end

        % Button pushed function: LimitsButton
        function LimitsButtonPushed(app, event)
            d = uiprogressdlg(app.UIFigure, 'Title', 'Kararlılık sınırları', 'Indeterminate', 'on', ...
                'Message', 'Toparlanılan en büyük başlangıç açısı ve itme ikiye bölme ile aranıyor...');
            try
                limits = stability_limits(readParams(app));
                app.ThetaLimitLabel.Text = sprintf('Toparlanılan en büyük başlangıç açısı %.1f°', limits.theta_max_deg);
                app.PushLimitLabel.Text = sprintf('Toparlanılan en büyük itme (0.2 s) %.2f N', limits.push_limit_N);
            catch err
                showError(app, err);
            end
            close(d);
        end

        % Button pushed function: OpenSimulinkButton
        function OpenSimulinkButtonPushed(app, event)
            try
                vars = model_variables(app_config(readParams(app)));
                names = fieldnames(vars);
                for k = 1:numel(names)
                    assignin('base', names{k}, vars.(names{k}));
                end
                open_pendulum_sim();
                setStatus(app, ['pendulum_sim bu parametrelerle açıldı; Simulink''te Run ile çalışır. ' ...
                    'Java varsa Mechanics Explorer Simscape Multibody modelini 3B gösterir.']);
            catch err
                showError(app, err);
            end
        end

        % Value changed function: FISDropDown
        function FISDropDownValueChanged(app, event)
            try
                app.FisView = string(app.FISDropDown.Value);
                showFis(app);
            catch err
                showError(app, err);
            end
        end

        % Button pushed function: CmpPIDDefaultsButton, CmpFLCDefaultsButton, CmpLUTDefaultsButton
        function CmpDefaultsButtonPushed(app, event)
            d = app_default_params();
            for s = findobj(event.Source.Parent, 'Type', 'uispinner')'
                s.Value = d.(s.Tag);
            end
        end

        % Button pushed function: CompareButton
        function CompareButtonPushed(app, event)
            pauseRun(app);
            p = readCompareParams(app);
            d = uiprogressdlg(app.UIFigure, 'Title', 'Karşılaştırma', 'Indeterminate', 'on', ...
                'Message', 'Kontrolsüz sistem ile PID-PID, FLC-FLC ve LUT-LUT kaskadları Simulink''te çalışıyor...');
            try
                [T, runs] = app_compare(p);
                showComparison(app, T, runs);
                p.controller = "open_loop";
                showOpenLoop(app, runs(string(T.Controller) == "Uncontrolled"), p);
            catch err
                showError(app, err);
            end
            close(d);
        end

        % Button pushed function: OpenLoopButton
        function OpenLoopButtonPushed(app, event)
            p = readParams(app);
            p.controller = "open_loop";
            d = uiprogressdlg(app.UIFigure, 'Title', 'Kontrolsüz yanıt', 'Indeterminate', 'on', ...
                'Message', 'Kontrolsüz sistem Simulink''te çalışıyor...');
            try
                showOpenLoop(app, run_simulation(app_config(p)), p);
                showModel(app, p);
            catch err
                showError(app, err);
            end
            close(d);
        end

        % Button pushed function: LUTStudyButton
        function LUTStudyButtonPushed(app, event)
            d = uiprogressdlg(app.UIFigure, 'Title', 'Çözünürlük çalışması', 'Indeterminate', 'on', ...
                'Message', 'FLC ve beş LUT ızgarası Simulink''te çalışıyor (yaklaşık 1 dk)...');
            try
                folder = tempname;
                showLutStudy(app, lut_resolution_study(folder, [5 9 17 33 65]), fullfile(folder, 'lut_resolution.png'));
            catch err
                showError(app, err);
            end
            close(d);
        end

        % Button pushed function: RobustnessButton
        function RobustnessButtonPushed(app, event)
            d = uiprogressdlg(app.UIFigure, 'Title', 'Dayanıklılık', 'Indeterminate', 'on', ...
                'Message', '7 parametre ve 2 itme senaryosu, üç kaskad Simulink''te çalışıyor (birkaç dakika)...');
            try
                folder = tempname;
                [P, D] = export_robustness(folder);
                showRobustness(app, P, D, fullfile(folder, 'push_response.png'));
            catch err
                showError(app, err);
            end
            close(d);
        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Create UIFigure and hide until all components are created
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [40 40 1600 900];
            app.UIFigure.Name = 'Ters sarkaç: kaskad denetim deneyi';
            app.UIFigure.Theme = 'light';
            app.UIFigure.CloseRequestFcn = createCallbackFcn(app, @UIFigureCloseRequest, true);

            % Create RootGrid
            app.RootGrid = uigridlayout(app.UIFigure);
            app.RootGrid.ColumnWidth = {'1x'};
            app.RootGrid.RowHeight = {44, '1x'};
            app.RootGrid.RowSpacing = 4;
            app.RootGrid.Padding = [8 4 8 8];

            % Create TitleGrid
            app.TitleGrid = uigridlayout(app.RootGrid);
            app.TitleGrid.ColumnWidth = {'1x', 340, '1x'};
            app.TitleGrid.RowHeight = {'1x'};
            app.TitleGrid.Padding = [4 0 4 0];
            app.TitleGrid.Layout.Row = 1;
            app.TitleGrid.Layout.Column = 1;

            % Create TitleLabel
            app.TitleLabel = uilabel(app.TitleGrid);
            app.TitleLabel.FontSize = 16;
            app.TitleLabel.FontWeight = 'bold';
            app.TitleLabel.Text = 'Ters sarkaç: kaskad denetim deneyi';
            app.TitleLabel.Layout.Row = 1;
            app.TitleLabel.Layout.Column = 1;

            % Create ControllerGroup
            app.ControllerGroup = uibuttongroup(app.TitleGrid);
            app.ControllerGroup.SelectionChangedFcn = createCallbackFcn(app, @ControllerGroupSelectionChanged, true);
            app.ControllerGroup.BorderType = 'none';
            app.ControllerGroup.Layout.Row = 1;
            app.ControllerGroup.Layout.Column = 2;

            % Create PIDToggle
            app.PIDToggle = uitogglebutton(app.ControllerGroup);
            app.PIDToggle.Tag = 'pid_cascade';
            app.PIDToggle.Text = 'PID-PID';
            app.PIDToggle.FontWeight = 'bold';
            app.PIDToggle.Position = [4 4 106 28];

            % Create FLCToggle
            app.FLCToggle = uitogglebutton(app.ControllerGroup);
            app.FLCToggle.Tag = 'fuzzy_cascade';
            app.FLCToggle.Text = 'FLC-FLC';
            app.FLCToggle.FontWeight = 'bold';
            app.FLCToggle.Position = [116 4 106 28];
            app.FLCToggle.Value = true;

            % Create LUTToggle
            app.LUTToggle = uitogglebutton(app.ControllerGroup);
            app.LUTToggle.Tag = 'lut_cascade';
            app.LUTToggle.Text = 'LUT-LUT';
            app.LUTToggle.FontWeight = 'bold';
            app.LUTToggle.Position = [228 4 106 28];

            % Create ThemeGrid
            app.ThemeGrid = uigridlayout(app.TitleGrid);
            app.ThemeGrid.ColumnWidth = {'1x', 140};
            app.ThemeGrid.RowHeight = {'1x'};
            app.ThemeGrid.Padding = [0 0 0 0];
            app.ThemeGrid.Layout.Row = 1;
            app.ThemeGrid.Layout.Column = 3;

            % Create ThemeSwitch
            app.ThemeSwitch = uiswitch(app.ThemeGrid, 'slider');
            app.ThemeSwitch.Items = {'Açık', 'Koyu'};
            app.ThemeSwitch.ValueChangedFcn = createCallbackFcn(app, @ThemeSwitchValueChanged, true);
            app.ThemeSwitch.Layout.Row = 1;
            app.ThemeSwitch.Layout.Column = 2;
            app.ThemeSwitch.Value = 'Açık';

            % Create MainTabGroup
            app.MainTabGroup = uitabgroup(app.RootGrid);
            app.MainTabGroup.SelectionChangedFcn = createCallbackFcn(app, @MainTabGroupSelectionChanged, true);
            app.MainTabGroup.Layout.Row = 2;
            app.MainTabGroup.Layout.Column = 1;

            % Create ExperimentTab
            app.ExperimentTab = uitab(app.MainTabGroup);
            app.ExperimentTab.Title = 'Deney';

            % Create ExperimentGrid
            app.ExperimentGrid = uigridlayout(app.ExperimentTab);
            app.ExperimentGrid.ColumnWidth = {'1x', 300};
            app.ExperimentGrid.RowHeight = {'1x', 40, 200, 24};
            app.ExperimentGrid.RowSpacing = 6;

            % Create SceneAxes
            app.SceneAxes = uiaxes(app.ExperimentGrid);
            app.SceneAxes.Layout.Row = 1;
            app.SceneAxes.Layout.Column = 1;

            % Create ControlGrid
            app.ControlGrid = uigridlayout(app.ExperimentGrid);
            app.ControlGrid.ColumnWidth = {84, 84, 66, 70, 46, 66, 60, 66, 52, 66, 72, 72, 120, '1x'};
            app.ControlGrid.RowHeight = {'1x'};
            app.ControlGrid.ColumnSpacing = 6;
            app.ControlGrid.Padding = [0 4 0 4];
            app.ControlGrid.Layout.Row = 2;
            app.ControlGrid.Layout.Column = 1;

            % Create RunButton
            app.RunButton = uibutton(app.ControlGrid, 'push');
            app.RunButton.ButtonPushedFcn = createCallbackFcn(app, @RunButtonPushed, true);
            app.RunButton.FontWeight = 'bold';
            app.RunButton.Text = 'Çalıştır';
            app.RunButton.Layout.Row = 1;
            app.RunButton.Layout.Column = 1;

            % Create RestartButton
            app.RestartButton = uibutton(app.ControlGrid, 'push');
            app.RestartButton.ButtonPushedFcn = createCallbackFcn(app, @RestartButtonPushed, true);
            app.RestartButton.Text = 'Baştan al';
            app.RestartButton.Layout.Row = 1;
            app.RestartButton.Layout.Column = 2;

            % Create TargetLabel
            app.TargetLabel = uilabel(app.ControlGrid);
            app.TargetLabel.HorizontalAlignment = 'right';
            app.TargetLabel.Text = 'Hedef (m)';
            app.TargetLabel.Layout.Row = 1;
            app.TargetLabel.Layout.Column = 3;

            % Create TargetSpinner
            app.TargetSpinner = uispinner(app.ControlGrid);
            app.TargetSpinner.Step = 0.1;
            app.TargetSpinner.Limits = [-4 4];
            app.TargetSpinner.ValueChangedFcn = createCallbackFcn(app, @ParamSpinnerValueChanged, true);
            app.TargetSpinner.Tag = 'step_amplitude';
            app.TargetSpinner.Layout.Row = 1;
            app.TargetSpinner.Layout.Column = 4;
            app.TargetSpinner.Value = 1;

            % Create Theta0Label
            app.Theta0Label = uilabel(app.ControlGrid);
            app.Theta0Label.HorizontalAlignment = 'right';
            app.Theta0Label.Text = 'θ0 (°)';
            app.Theta0Label.Layout.Row = 1;
            app.Theta0Label.Layout.Column = 5;

            % Create Theta0Spinner
            app.Theta0Spinner = uispinner(app.ControlGrid);
            app.Theta0Spinner.Limits = [-60 60];
            app.Theta0Spinner.ValueChangedFcn = createCallbackFcn(app, @ParamSpinnerValueChanged, true);
            app.Theta0Spinner.Tag = 'theta0';
            app.Theta0Spinner.Layout.Row = 1;
            app.Theta0Spinner.Layout.Column = 6;

            % Create PushLabel
            app.PushLabel = uilabel(app.ControlGrid);
            app.PushLabel.HorizontalAlignment = 'right';
            app.PushLabel.Text = 'İtme (N)';
            app.PushLabel.Layout.Row = 1;
            app.PushLabel.Layout.Column = 7;

            % Create PushSpinner
            app.PushSpinner = uispinner(app.ControlGrid);
            app.PushSpinner.Step = 0.5;
            app.PushSpinner.Limits = [0 50];
            app.PushSpinner.Layout.Row = 1;
            app.PushSpinner.Layout.Column = 8;
            app.PushSpinner.Value = 2;

            % Create PushDurationLabel
            app.PushDurationLabel = uilabel(app.ControlGrid);
            app.PushDurationLabel.HorizontalAlignment = 'right';
            app.PushDurationLabel.Text = 'Süre (s)';
            app.PushDurationLabel.Layout.Row = 1;
            app.PushDurationLabel.Layout.Column = 9;

            % Create PushDurationSpinner
            app.PushDurationSpinner = uispinner(app.ControlGrid);
            app.PushDurationSpinner.Step = 0.05;
            app.PushDurationSpinner.Limits = [0.01 2];
            app.PushDurationSpinner.Layout.Row = 1;
            app.PushDurationSpinner.Layout.Column = 10;
            app.PushDurationSpinner.Value = 0.2;

            % Create PushLeftButton
            app.PushLeftButton = uibutton(app.ControlGrid, 'push');
            app.PushLeftButton.ButtonPushedFcn = createCallbackFcn(app, @PushLeftButtonPushed, true);
            app.PushLeftButton.Text = 'Sola it';
            app.PushLeftButton.Layout.Row = 1;
            app.PushLeftButton.Layout.Column = 11;

            % Create PushRightButton
            app.PushRightButton = uibutton(app.ControlGrid, 'push');
            app.PushRightButton.ButtonPushedFcn = createCallbackFcn(app, @PushRightButtonPushed, true);
            app.PushRightButton.Text = 'Sağa it';
            app.PushRightButton.Layout.Row = 1;
            app.PushRightButton.Layout.Column = 12;

            % Create ViewDropDown
            app.ViewDropDown = uidropdown(app.ControlGrid);
            app.ViewDropDown.Items = {'Arabayı izle', 'Tüm ray'};
            app.ViewDropDown.ItemsData = {'follow', 'overview'};
            app.ViewDropDown.ValueChangedFcn = createCallbackFcn(app, @ViewDropDownValueChanged, true);
            app.ViewDropDown.Layout.Row = 1;
            app.ViewDropDown.Layout.Column = 13;
            app.ViewDropDown.Value = 'follow';

            % Create OpenSimulinkButton
            app.OpenSimulinkButton = uibutton(app.ControlGrid, 'push');
            app.OpenSimulinkButton.ButtonPushedFcn = createCallbackFcn(app, @OpenSimulinkButtonPushed, true);
            app.OpenSimulinkButton.Text = 'Simulink''te aç';
            app.OpenSimulinkButton.Layout.Row = 1;
            app.OpenSimulinkButton.Layout.Column = 14;

            % Create PlotGrid
            app.PlotGrid = uigridlayout(app.ExperimentGrid);
            app.PlotGrid.ColumnWidth = {'1x', '1x', '1x'};
            app.PlotGrid.RowHeight = {'1x'};
            app.PlotGrid.Padding = [0 0 0 0];
            app.PlotGrid.Layout.Row = 3;
            app.PlotGrid.Layout.Column = 1;

            % Create PosAxes
            app.PosAxes = uiaxes(app.PlotGrid);
            title(app.PosAxes, 'Araba konumu')
            xlabel(app.PosAxes, 'Zaman (s)')
            ylabel(app.PosAxes, 'Araba konumu (m)')
            app.PosAxes.XGrid = 'on';
            app.PosAxes.YGrid = 'on';
            app.PosAxes.Layout.Row = 1;
            app.PosAxes.Layout.Column = 1;

            % Create AngleAxes
            app.AngleAxes = uiaxes(app.PlotGrid);
            title(app.AngleAxes, 'Çubuk açısı')
            xlabel(app.AngleAxes, 'Zaman (s)')
            ylabel(app.AngleAxes, 'Çubuk açısı (rad)')
            app.AngleAxes.XGrid = 'on';
            app.AngleAxes.YGrid = 'on';
            app.AngleAxes.Layout.Row = 1;
            app.AngleAxes.Layout.Column = 2;

            % Create ForceAxes
            app.ForceAxes = uiaxes(app.PlotGrid);
            title(app.ForceAxes, 'Arabaya kuvvet')
            xlabel(app.ForceAxes, 'Zaman (s)')
            ylabel(app.ForceAxes, 'Kuvvet (N)')
            app.ForceAxes.XGrid = 'on';
            app.ForceAxes.YGrid = 'on';
            app.ForceAxes.Layout.Row = 1;
            app.ForceAxes.Layout.Column = 3;

            % Create StatusLabel
            app.StatusLabel = uilabel(app.ExperimentGrid);
            app.StatusLabel.Text = '';
            app.StatusLabel.Layout.Row = 4;
            app.StatusLabel.Layout.Column = 1;

            % Create ParamPanel
            app.ParamPanel = uipanel(app.ExperimentGrid);
            app.ParamPanel.Title = 'Parametreler';
            app.ParamPanel.Layout.Row = [1 4];
            app.ParamPanel.Layout.Column = 2;

            % Create ParamGrid
            app.ParamGrid = uigridlayout(app.ParamPanel);
            app.ParamGrid.ColumnWidth = {'1x'};
            app.ParamGrid.RowHeight = {130, 186, 28, 158, 186};
            app.ParamGrid.RowSpacing = 8;
            app.ParamGrid.Padding = [6 6 6 6];
            app.ParamGrid.Scrollable = 'on';

            % Create InnerPanel
            app.InnerPanel = uipanel(app.ParamGrid);
            app.InnerPanel.Title = 'İç döngü (açı)';
            app.InnerPanel.Layout.Row = 1;
            app.InnerPanel.Layout.Column = 1;

            % Create InnerGrid
            app.InnerGrid = uigridlayout(app.InnerPanel);
            app.InnerGrid.ColumnWidth = {'1x', 96};
            app.InnerGrid.RowHeight = {24, 24, 24};
            app.InnerGrid.RowSpacing = 6;
            app.InnerGrid.Padding = [8 6 8 6];

            % Create OuterPanel
            app.OuterPanel = uipanel(app.ParamGrid);
            app.OuterPanel.Title = 'Dış döngü (konum)';
            app.OuterPanel.Layout.Row = 2;
            app.OuterPanel.Layout.Column = 1;

            % Create OuterGrid
            app.OuterGrid = uigridlayout(app.OuterPanel);
            app.OuterGrid.ColumnWidth = {'1x', 96};
            app.OuterGrid.RowHeight = {24, 24, 24, 24, 0};
            app.OuterGrid.RowSpacing = 6;
            app.OuterGrid.Padding = [8 6 8 6];

            % Create Inner1Label
            app.Inner1Label = uilabel(app.InnerGrid);
            app.Inner1Label.Text = '';
            app.Inner1Label.Layout.Row = 1;
            app.Inner1Label.Layout.Column = 1;

            % Create Inner1Spinner
            app.Inner1Spinner = uispinner(app.InnerGrid);
            app.Inner1Spinner.Step = 0.1;
            app.Inner1Spinner.Limits = [0 Inf];
            app.Inner1Spinner.ValueChangedFcn = createCallbackFcn(app, @ParamSpinnerValueChanged, true);
            app.Inner1Spinner.Tag = 'Inner1';
            app.Inner1Spinner.Layout.Row = 1;
            app.Inner1Spinner.Layout.Column = 2;

            % Create Inner2Label
            app.Inner2Label = uilabel(app.InnerGrid);
            app.Inner2Label.Text = '';
            app.Inner2Label.Layout.Row = 2;
            app.Inner2Label.Layout.Column = 1;

            % Create Inner2Spinner
            app.Inner2Spinner = uispinner(app.InnerGrid);
            app.Inner2Spinner.Step = 0.1;
            app.Inner2Spinner.Limits = [0 Inf];
            app.Inner2Spinner.ValueChangedFcn = createCallbackFcn(app, @ParamSpinnerValueChanged, true);
            app.Inner2Spinner.Tag = 'Inner2';
            app.Inner2Spinner.Layout.Row = 2;
            app.Inner2Spinner.Layout.Column = 2;

            % Create Inner3Label
            app.Inner3Label = uilabel(app.InnerGrid);
            app.Inner3Label.Text = '';
            app.Inner3Label.Layout.Row = 3;
            app.Inner3Label.Layout.Column = 1;

            % Create Inner3Spinner
            app.Inner3Spinner = uispinner(app.InnerGrid);
            app.Inner3Spinner.Step = 0.1;
            app.Inner3Spinner.Limits = [0 Inf];
            app.Inner3Spinner.ValueChangedFcn = createCallbackFcn(app, @ParamSpinnerValueChanged, true);
            app.Inner3Spinner.Tag = 'Inner3';
            app.Inner3Spinner.Layout.Row = 3;
            app.Inner3Spinner.Layout.Column = 2;

            % Create Outer1Label
            app.Outer1Label = uilabel(app.OuterGrid);
            app.Outer1Label.Text = '';
            app.Outer1Label.Layout.Row = 1;
            app.Outer1Label.Layout.Column = 1;

            % Create Outer1Spinner
            app.Outer1Spinner = uispinner(app.OuterGrid);
            app.Outer1Spinner.Step = 0.01;
            app.Outer1Spinner.Limits = [0 Inf];
            app.Outer1Spinner.ValueChangedFcn = createCallbackFcn(app, @ParamSpinnerValueChanged, true);
            app.Outer1Spinner.Tag = 'Outer1';
            app.Outer1Spinner.Layout.Row = 1;
            app.Outer1Spinner.Layout.Column = 2;

            % Create Outer2Label
            app.Outer2Label = uilabel(app.OuterGrid);
            app.Outer2Label.Text = '';
            app.Outer2Label.Layout.Row = 2;
            app.Outer2Label.Layout.Column = 1;

            % Create Outer2Spinner
            app.Outer2Spinner = uispinner(app.OuterGrid);
            app.Outer2Spinner.Step = 0.01;
            app.Outer2Spinner.Limits = [0 Inf];
            app.Outer2Spinner.ValueChangedFcn = createCallbackFcn(app, @ParamSpinnerValueChanged, true);
            app.Outer2Spinner.Tag = 'Outer2';
            app.Outer2Spinner.Layout.Row = 2;
            app.Outer2Spinner.Layout.Column = 2;

            % Create Outer3Label
            app.Outer3Label = uilabel(app.OuterGrid);
            app.Outer3Label.Text = '';
            app.Outer3Label.Layout.Row = 3;
            app.Outer3Label.Layout.Column = 1;

            % Create Outer3Spinner
            app.Outer3Spinner = uispinner(app.OuterGrid);
            app.Outer3Spinner.Step = 0.01;
            app.Outer3Spinner.Limits = [0 Inf];
            app.Outer3Spinner.ValueChangedFcn = createCallbackFcn(app, @ParamSpinnerValueChanged, true);
            app.Outer3Spinner.Tag = 'Outer3';
            app.Outer3Spinner.Layout.Row = 3;
            app.Outer3Spinner.Layout.Column = 2;

            % Create RefLimitLabel
            app.RefLimitLabel = uilabel(app.OuterGrid);
            app.RefLimitLabel.Text = 'Açı referans sınırı (rad)';
            app.RefLimitLabel.Layout.Row = 4;
            app.RefLimitLabel.Layout.Column = 1;

            % Create RefLimitSpinner
            app.RefLimitSpinner = uispinner(app.OuterGrid);
            app.RefLimitSpinner.Step = 0.01;
            app.RefLimitSpinner.Limits = [0.01 1.5];
            app.RefLimitSpinner.ValueChangedFcn = createCallbackFcn(app, @ParamSpinnerValueChanged, true);
            app.RefLimitSpinner.Tag = 'RefLimit';
            app.RefLimitSpinner.Layout.Row = 4;
            app.RefLimitSpinner.Layout.Column = 2;
            app.RefLimitSpinner.Value = 0.3;

            % Create LutPointsLabel
            app.LutPointsLabel = uilabel(app.OuterGrid);
            app.LutPointsLabel.Visible = 'off';
            app.LutPointsLabel.Text = 'Arama tablosu ızgarası N';
            app.LutPointsLabel.Layout.Row = 5;
            app.LutPointsLabel.Layout.Column = 1;

            % Create LutPointsSpinner
            app.LutPointsSpinner = uispinner(app.OuterGrid);
            app.LutPointsSpinner.Limits = [2 257];
            app.LutPointsSpinner.RoundFractionalValues = 'on';
            app.LutPointsSpinner.Visible = 'off';
            app.LutPointsSpinner.ValueChangedFcn = createCallbackFcn(app, @ParamSpinnerValueChanged, true);
            app.LutPointsSpinner.Tag = 'lut_points';
            app.LutPointsSpinner.Layout.Row = 5;
            app.LutPointsSpinner.Layout.Column = 2;
            app.LutPointsSpinner.Value = 65;

            % Create GainDefaultsButton
            app.GainDefaultsButton = uibutton(app.ParamGrid, 'push');
            app.GainDefaultsButton.ButtonPushedFcn = createCallbackFcn(app, @GainDefaultsButtonPushed, true);
            app.GainDefaultsButton.Text = 'Rapor değerlerine dön';
            app.GainDefaultsButton.Layout.Row = 3;
            app.GainDefaultsButton.Layout.Column = 1;

            % Create SystemPanel
            app.SystemPanel = uipanel(app.ParamGrid);
            app.SystemPanel.Title = 'Sistem';
            app.SystemPanel.Layout.Row = 4;
            app.SystemPanel.Layout.Column = 1;

            % Create SystemGrid
            app.SystemGrid = uigridlayout(app.SystemPanel);
            app.SystemGrid.ColumnWidth = {'1x', 96};
            app.SystemGrid.RowHeight = {24, 24, 24, 26};
            app.SystemGrid.RowSpacing = 6;
            app.SystemGrid.Padding = [8 6 8 6];

            % Create CartMassLabel
            app.CartMassLabel = uilabel(app.SystemGrid);
            app.CartMassLabel.Text = 'M (kg)';
            app.CartMassLabel.Layout.Row = 1;
            app.CartMassLabel.Layout.Column = 1;

            % Create CartMassSpinner
            app.CartMassSpinner = uispinner(app.SystemGrid);
            app.CartMassSpinner.Step = 0.1;
            app.CartMassSpinner.Limits = [0.05 50];
            app.CartMassSpinner.ValueChangedFcn = createCallbackFcn(app, @ParamSpinnerValueChanged, true);
            app.CartMassSpinner.Tag = 'M';
            app.CartMassSpinner.Layout.Row = 1;
            app.CartMassSpinner.Layout.Column = 2;
            app.CartMassSpinner.Value = 1;

            % Create RodMassLabel
            app.RodMassLabel = uilabel(app.SystemGrid);
            app.RodMassLabel.Text = 'm (kg)';
            app.RodMassLabel.Layout.Row = 2;
            app.RodMassLabel.Layout.Column = 1;

            % Create RodMassSpinner
            app.RodMassSpinner = uispinner(app.SystemGrid);
            app.RodMassSpinner.Step = 0.05;
            app.RodMassSpinner.Limits = [0.01 20];
            app.RodMassSpinner.ValueChangedFcn = createCallbackFcn(app, @ParamSpinnerValueChanged, true);
            app.RodMassSpinner.Tag = 'm';
            app.RodMassSpinner.Layout.Row = 2;
            app.RodMassSpinner.Layout.Column = 2;
            app.RodMassSpinner.Value = 0.5;

            % Create RodLengthLabel
            app.RodLengthLabel = uilabel(app.SystemGrid);
            app.RodLengthLabel.Text = 'l (m), çubuk yarı boyu';
            app.RodLengthLabel.Layout.Row = 3;
            app.RodLengthLabel.Layout.Column = 1;

            % Create RodLengthSpinner
            app.RodLengthSpinner = uispinner(app.SystemGrid);
            app.RodLengthSpinner.Step = 0.05;
            app.RodLengthSpinner.Limits = [0.05 5];
            app.RodLengthSpinner.ValueChangedFcn = createCallbackFcn(app, @ParamSpinnerValueChanged, true);
            app.RodLengthSpinner.Tag = 'l';
            app.RodLengthSpinner.Layout.Row = 3;
            app.RodLengthSpinner.Layout.Column = 2;
            app.RodLengthSpinner.Value = 0.5;

            % Create SystemDefaultsButton
            app.SystemDefaultsButton = uibutton(app.SystemGrid, 'push');
            app.SystemDefaultsButton.ButtonPushedFcn = createCallbackFcn(app, @SystemDefaultsButtonPushed, true);
            app.SystemDefaultsButton.Text = 'Rapor değerleri';
            app.SystemDefaultsButton.Layout.Row = 4;
            app.SystemDefaultsButton.Layout.Column = [1 2];

            % Create StabilityPanel
            app.StabilityPanel = uipanel(app.ParamGrid);
            app.StabilityPanel.Title = 'Kararlılık';
            app.StabilityPanel.Layout.Row = 5;
            app.StabilityPanel.Layout.Column = 1;

            % Create StabilityGrid
            app.StabilityGrid = uigridlayout(app.StabilityPanel);
            app.StabilityGrid.ColumnWidth = {'1x'};
            app.StabilityGrid.RowHeight = {32, 32, 32, 26};
            app.StabilityGrid.RowSpacing = 4;
            app.StabilityGrid.Padding = [8 6 8 6];

            % Create PoleLabel
            app.PoleLabel = uilabel(app.StabilityGrid);
            app.PoleLabel.WordWrap = 'on';
            app.PoleLabel.FontWeight = 'bold';
            app.PoleLabel.Text = '';
            app.PoleLabel.Layout.Row = 1;
            app.PoleLabel.Layout.Column = 1;

            % Create ThetaLimitLabel
            app.ThetaLimitLabel = uilabel(app.StabilityGrid);
            app.ThetaLimitLabel.WordWrap = 'on';
            app.ThetaLimitLabel.Text = '';
            app.ThetaLimitLabel.Layout.Row = 2;
            app.ThetaLimitLabel.Layout.Column = 1;

            % Create PushLimitLabel
            app.PushLimitLabel = uilabel(app.StabilityGrid);
            app.PushLimitLabel.WordWrap = 'on';
            app.PushLimitLabel.Text = '';
            app.PushLimitLabel.Layout.Row = 3;
            app.PushLimitLabel.Layout.Column = 1;

            % Create LimitsButton
            app.LimitsButton = uibutton(app.StabilityGrid, 'push');
            app.LimitsButton.ButtonPushedFcn = createCallbackFcn(app, @LimitsButtonPushed, true);
            app.LimitsButton.Text = 'Sınırları hesapla';
            app.LimitsButton.Layout.Row = 4;
            app.LimitsButton.Layout.Column = 1;

            % Create CompareTab
            app.CompareTab = uitab(app.MainTabGroup);
            app.CompareTab.Title = 'Karşılaştırma';

            % Create CompareGrid
            app.CompareGrid = uigridlayout(app.CompareTab);
            app.CompareGrid.ColumnWidth = {'1x', '1x', '1x'};
            app.CompareGrid.RowHeight = {266, 30, 150, '1x'};
            app.CompareGrid.RowSpacing = 8;

            % Create CmpPIDPanel
            app.CmpPIDPanel = uipanel(app.CompareGrid);
            app.CmpPIDPanel.Title = 'PID-PID';
            app.CmpPIDPanel.Layout.Row = 1;
            app.CmpPIDPanel.Layout.Column = 1;

            % Create CmpPIDGrid
            app.CmpPIDGrid = uigridlayout(app.CmpPIDPanel);
            app.CmpPIDGrid.ColumnWidth = {'1x', 96};
            app.CmpPIDGrid.RowHeight = {22, 22, 22, 22, 22, 22, '1x', 26};
            app.CmpPIDGrid.RowSpacing = 4;
            app.CmpPIDGrid.Padding = [8 6 8 6];

            % Create CmpPIDInnerKpLabel
            app.CmpPIDInnerKpLabel = uilabel(app.CmpPIDGrid);
            app.CmpPIDInnerKpLabel.Text = 'İç Kp';
            app.CmpPIDInnerKpLabel.Layout.Row = 1;
            app.CmpPIDInnerKpLabel.Layout.Column = 1;

            % Create CmpPIDInnerKpSpinner
            app.CmpPIDInnerKpSpinner = uispinner(app.CmpPIDGrid);
            app.CmpPIDInnerKpSpinner.Limits = [0 Inf];
            app.CmpPIDInnerKpSpinner.Tag = 'pid_inner_kp';
            app.CmpPIDInnerKpSpinner.Layout.Row = 1;
            app.CmpPIDInnerKpSpinner.Layout.Column = 2;

            % Create CmpPIDInnerKiLabel
            app.CmpPIDInnerKiLabel = uilabel(app.CmpPIDGrid);
            app.CmpPIDInnerKiLabel.Text = 'İç Ki';
            app.CmpPIDInnerKiLabel.Layout.Row = 2;
            app.CmpPIDInnerKiLabel.Layout.Column = 1;

            % Create CmpPIDInnerKiSpinner
            app.CmpPIDInnerKiSpinner = uispinner(app.CmpPIDGrid);
            app.CmpPIDInnerKiSpinner.Limits = [0 Inf];
            app.CmpPIDInnerKiSpinner.Tag = 'pid_inner_ki';
            app.CmpPIDInnerKiSpinner.Layout.Row = 2;
            app.CmpPIDInnerKiSpinner.Layout.Column = 2;

            % Create CmpPIDInnerKdLabel
            app.CmpPIDInnerKdLabel = uilabel(app.CmpPIDGrid);
            app.CmpPIDInnerKdLabel.Text = 'İç Kd';
            app.CmpPIDInnerKdLabel.Layout.Row = 3;
            app.CmpPIDInnerKdLabel.Layout.Column = 1;

            % Create CmpPIDInnerKdSpinner
            app.CmpPIDInnerKdSpinner = uispinner(app.CmpPIDGrid);
            app.CmpPIDInnerKdSpinner.Step = 0.1;
            app.CmpPIDInnerKdSpinner.Limits = [0 Inf];
            app.CmpPIDInnerKdSpinner.Tag = 'pid_inner_kd';
            app.CmpPIDInnerKdSpinner.Layout.Row = 3;
            app.CmpPIDInnerKdSpinner.Layout.Column = 2;

            % Create CmpPIDOuterKpLabel
            app.CmpPIDOuterKpLabel = uilabel(app.CmpPIDGrid);
            app.CmpPIDOuterKpLabel.Text = 'Dış Kp';
            app.CmpPIDOuterKpLabel.Layout.Row = 4;
            app.CmpPIDOuterKpLabel.Layout.Column = 1;

            % Create CmpPIDOuterKpSpinner
            app.CmpPIDOuterKpSpinner = uispinner(app.CmpPIDGrid);
            app.CmpPIDOuterKpSpinner.Step = 0.01;
            app.CmpPIDOuterKpSpinner.Limits = [0 Inf];
            app.CmpPIDOuterKpSpinner.Tag = 'pid_outer_kp';
            app.CmpPIDOuterKpSpinner.Layout.Row = 4;
            app.CmpPIDOuterKpSpinner.Layout.Column = 2;

            % Create CmpPIDOuterKiLabel
            app.CmpPIDOuterKiLabel = uilabel(app.CmpPIDGrid);
            app.CmpPIDOuterKiLabel.Text = 'Dış Ki';
            app.CmpPIDOuterKiLabel.Layout.Row = 5;
            app.CmpPIDOuterKiLabel.Layout.Column = 1;

            % Create CmpPIDOuterKiSpinner
            app.CmpPIDOuterKiSpinner = uispinner(app.CmpPIDGrid);
            app.CmpPIDOuterKiSpinner.Step = 0.001;
            app.CmpPIDOuterKiSpinner.Limits = [0 Inf];
            app.CmpPIDOuterKiSpinner.Tag = 'pid_outer_ki';
            app.CmpPIDOuterKiSpinner.Layout.Row = 5;
            app.CmpPIDOuterKiSpinner.Layout.Column = 2;

            % Create CmpPIDOuterKdLabel
            app.CmpPIDOuterKdLabel = uilabel(app.CmpPIDGrid);
            app.CmpPIDOuterKdLabel.Text = 'Dış Kd';
            app.CmpPIDOuterKdLabel.Layout.Row = 6;
            app.CmpPIDOuterKdLabel.Layout.Column = 1;

            % Create CmpPIDOuterKdSpinner
            app.CmpPIDOuterKdSpinner = uispinner(app.CmpPIDGrid);
            app.CmpPIDOuterKdSpinner.Step = 0.01;
            app.CmpPIDOuterKdSpinner.Limits = [0 Inf];
            app.CmpPIDOuterKdSpinner.Tag = 'pid_outer_kd';
            app.CmpPIDOuterKdSpinner.Layout.Row = 6;
            app.CmpPIDOuterKdSpinner.Layout.Column = 2;

            % Create CmpPIDNoteLabel
            app.CmpPIDNoteLabel = uilabel(app.CmpPIDGrid);
            app.CmpPIDNoteLabel.VerticalAlignment = 'top';
            app.CmpPIDNoteLabel.WordWrap = 'on';
            app.CmpPIDNoteLabel.Text = 'Açı referans sınırı FLC-FLC ile ortaktır.';
            app.CmpPIDNoteLabel.Layout.Row = 7;
            app.CmpPIDNoteLabel.Layout.Column = [1 2];

            % Create CmpPIDDefaultsButton
            app.CmpPIDDefaultsButton = uibutton(app.CmpPIDGrid, 'push');
            app.CmpPIDDefaultsButton.ButtonPushedFcn = createCallbackFcn(app, @CmpDefaultsButtonPushed, true);
            app.CmpPIDDefaultsButton.Text = 'Rapor değerleri';
            app.CmpPIDDefaultsButton.Layout.Row = 8;
            app.CmpPIDDefaultsButton.Layout.Column = [1 2];

            % Create CmpFLCPanel
            app.CmpFLCPanel = uipanel(app.CompareGrid);
            app.CmpFLCPanel.Title = 'FLC-FLC';
            app.CmpFLCPanel.Layout.Row = 1;
            app.CmpFLCPanel.Layout.Column = 2;

            % Create CmpFLCGrid
            app.CmpFLCGrid = uigridlayout(app.CmpFLCPanel);
            app.CmpFLCGrid.ColumnWidth = {'1x', 96};
            app.CmpFLCGrid.RowHeight = {22, 22, 22, 22, 22, 22, 22, '1x', 26};
            app.CmpFLCGrid.RowSpacing = 4;
            app.CmpFLCGrid.Padding = [8 6 8 6];

            % Create CmpFLCInnerG0Label
            app.CmpFLCInnerG0Label = uilabel(app.CmpFLCGrid);
            app.CmpFLCInnerG0Label.Text = 'İç g0';
            app.CmpFLCInnerG0Label.Layout.Row = 1;
            app.CmpFLCInnerG0Label.Layout.Column = 1;

            % Create CmpFLCInnerG0Spinner
            app.CmpFLCInnerG0Spinner = uispinner(app.CmpFLCGrid);
            app.CmpFLCInnerG0Spinner.Step = 0.1;
            app.CmpFLCInnerG0Spinner.Limits = [0 Inf];
            app.CmpFLCInnerG0Spinner.Tag = 'flc_inner_g0';
            app.CmpFLCInnerG0Spinner.Layout.Row = 1;
            app.CmpFLCInnerG0Spinner.Layout.Column = 2;

            % Create CmpFLCInnerG1Label
            app.CmpFLCInnerG1Label = uilabel(app.CmpFLCGrid);
            app.CmpFLCInnerG1Label.Text = 'İç g1';
            app.CmpFLCInnerG1Label.Layout.Row = 2;
            app.CmpFLCInnerG1Label.Layout.Column = 1;

            % Create CmpFLCInnerG1Spinner
            app.CmpFLCInnerG1Spinner = uispinner(app.CmpFLCGrid);
            app.CmpFLCInnerG1Spinner.Step = 0.01;
            app.CmpFLCInnerG1Spinner.Limits = [0 Inf];
            app.CmpFLCInnerG1Spinner.Tag = 'flc_inner_g1';
            app.CmpFLCInnerG1Spinner.Layout.Row = 2;
            app.CmpFLCInnerG1Spinner.Layout.Column = 2;

            % Create CmpFLCInnerHLabel
            app.CmpFLCInnerHLabel = uilabel(app.CmpFLCGrid);
            app.CmpFLCInnerHLabel.Text = 'İç h';
            app.CmpFLCInnerHLabel.Layout.Row = 3;
            app.CmpFLCInnerHLabel.Layout.Column = 1;

            % Create CmpFLCInnerHSpinner
            app.CmpFLCInnerHSpinner = uispinner(app.CmpFLCGrid);
            app.CmpFLCInnerHSpinner.Step = 0.1;
            app.CmpFLCInnerHSpinner.Limits = [0 Inf];
            app.CmpFLCInnerHSpinner.Tag = 'flc_inner_h';
            app.CmpFLCInnerHSpinner.Layout.Row = 3;
            app.CmpFLCInnerHSpinner.Layout.Column = 2;

            % Create CmpFLCOuterG0Label
            app.CmpFLCOuterG0Label = uilabel(app.CmpFLCGrid);
            app.CmpFLCOuterG0Label.Text = 'Dış g0';
            app.CmpFLCOuterG0Label.Layout.Row = 4;
            app.CmpFLCOuterG0Label.Layout.Column = 1;

            % Create CmpFLCOuterG0Spinner
            app.CmpFLCOuterG0Spinner = uispinner(app.CmpFLCGrid);
            app.CmpFLCOuterG0Spinner.Step = 0.01;
            app.CmpFLCOuterG0Spinner.Limits = [0 Inf];
            app.CmpFLCOuterG0Spinner.Tag = 'flc_outer_g0';
            app.CmpFLCOuterG0Spinner.Layout.Row = 4;
            app.CmpFLCOuterG0Spinner.Layout.Column = 2;

            % Create CmpFLCOuterG1Label
            app.CmpFLCOuterG1Label = uilabel(app.CmpFLCGrid);
            app.CmpFLCOuterG1Label.Text = 'Dış g1';
            app.CmpFLCOuterG1Label.Layout.Row = 5;
            app.CmpFLCOuterG1Label.Layout.Column = 1;

            % Create CmpFLCOuterG1Spinner
            app.CmpFLCOuterG1Spinner = uispinner(app.CmpFLCGrid);
            app.CmpFLCOuterG1Spinner.Step = 0.01;
            app.CmpFLCOuterG1Spinner.Limits = [0 Inf];
            app.CmpFLCOuterG1Spinner.Tag = 'flc_outer_g1';
            app.CmpFLCOuterG1Spinner.Layout.Row = 5;
            app.CmpFLCOuterG1Spinner.Layout.Column = 2;

            % Create CmpFLCOuterHLabel
            app.CmpFLCOuterHLabel = uilabel(app.CmpFLCGrid);
            app.CmpFLCOuterHLabel.Text = 'Dış h';
            app.CmpFLCOuterHLabel.Layout.Row = 6;
            app.CmpFLCOuterHLabel.Layout.Column = 1;

            % Create CmpFLCOuterHSpinner
            app.CmpFLCOuterHSpinner = uispinner(app.CmpFLCGrid);
            app.CmpFLCOuterHSpinner.Step = 0.01;
            app.CmpFLCOuterHSpinner.Limits = [0 Inf];
            app.CmpFLCOuterHSpinner.Tag = 'flc_outer_h';
            app.CmpFLCOuterHSpinner.Layout.Row = 6;
            app.CmpFLCOuterHSpinner.Layout.Column = 2;

            % Create CmpFLCRefLimitLabel
            app.CmpFLCRefLimitLabel = uilabel(app.CmpFLCGrid);
            app.CmpFLCRefLimitLabel.Text = 'Açı referans sınırı (rad)';
            app.CmpFLCRefLimitLabel.Layout.Row = 7;
            app.CmpFLCRefLimitLabel.Layout.Column = 1;

            % Create CmpFLCRefLimitSpinner
            app.CmpFLCRefLimitSpinner = uispinner(app.CmpFLCGrid);
            app.CmpFLCRefLimitSpinner.Step = 0.01;
            app.CmpFLCRefLimitSpinner.Limits = [0.01 1.5];
            app.CmpFLCRefLimitSpinner.Tag = 'ref_limit';
            app.CmpFLCRefLimitSpinner.Layout.Row = 7;
            app.CmpFLCRefLimitSpinner.Layout.Column = 2;
            app.CmpFLCRefLimitSpinner.Value = 0.01;

            % Create CmpFLCDefaultsButton
            app.CmpFLCDefaultsButton = uibutton(app.CmpFLCGrid, 'push');
            app.CmpFLCDefaultsButton.ButtonPushedFcn = createCallbackFcn(app, @CmpDefaultsButtonPushed, true);
            app.CmpFLCDefaultsButton.Text = 'Rapor değerleri';
            app.CmpFLCDefaultsButton.Layout.Row = 9;
            app.CmpFLCDefaultsButton.Layout.Column = [1 2];

            % Create CmpLUTPanel
            app.CmpLUTPanel = uipanel(app.CompareGrid);
            app.CmpLUTPanel.Title = 'LUT-LUT';
            app.CmpLUTPanel.Layout.Row = 1;
            app.CmpLUTPanel.Layout.Column = 3;

            % Create CmpLUTGrid
            app.CmpLUTGrid = uigridlayout(app.CmpLUTPanel);
            app.CmpLUTGrid.ColumnWidth = {'1x', 96};
            app.CmpLUTGrid.RowHeight = {22, 22, 22, 22, 22, 22, 22, 22, '1x', 26};
            app.CmpLUTGrid.RowSpacing = 4;
            app.CmpLUTGrid.Padding = [8 6 8 6];

            % Create CmpLUTInnerG0Label
            app.CmpLUTInnerG0Label = uilabel(app.CmpLUTGrid);
            app.CmpLUTInnerG0Label.Text = 'İç g0';
            app.CmpLUTInnerG0Label.Layout.Row = 1;
            app.CmpLUTInnerG0Label.Layout.Column = 1;

            % Create CmpLUTInnerG0Spinner
            app.CmpLUTInnerG0Spinner = uispinner(app.CmpLUTGrid);
            app.CmpLUTInnerG0Spinner.Step = 0.1;
            app.CmpLUTInnerG0Spinner.Limits = [0 Inf];
            app.CmpLUTInnerG0Spinner.Tag = 'lut_inner_g0';
            app.CmpLUTInnerG0Spinner.Layout.Row = 1;
            app.CmpLUTInnerG0Spinner.Layout.Column = 2;

            % Create CmpLUTInnerG1Label
            app.CmpLUTInnerG1Label = uilabel(app.CmpLUTGrid);
            app.CmpLUTInnerG1Label.Text = 'İç g1';
            app.CmpLUTInnerG1Label.Layout.Row = 2;
            app.CmpLUTInnerG1Label.Layout.Column = 1;

            % Create CmpLUTInnerG1Spinner
            app.CmpLUTInnerG1Spinner = uispinner(app.CmpLUTGrid);
            app.CmpLUTInnerG1Spinner.Step = 0.01;
            app.CmpLUTInnerG1Spinner.Limits = [0 Inf];
            app.CmpLUTInnerG1Spinner.Tag = 'lut_inner_g1';
            app.CmpLUTInnerG1Spinner.Layout.Row = 2;
            app.CmpLUTInnerG1Spinner.Layout.Column = 2;

            % Create CmpLUTInnerHLabel
            app.CmpLUTInnerHLabel = uilabel(app.CmpLUTGrid);
            app.CmpLUTInnerHLabel.Text = 'İç h';
            app.CmpLUTInnerHLabel.Layout.Row = 3;
            app.CmpLUTInnerHLabel.Layout.Column = 1;

            % Create CmpLUTInnerHSpinner
            app.CmpLUTInnerHSpinner = uispinner(app.CmpLUTGrid);
            app.CmpLUTInnerHSpinner.Step = 0.1;
            app.CmpLUTInnerHSpinner.Limits = [0 Inf];
            app.CmpLUTInnerHSpinner.Tag = 'lut_inner_h';
            app.CmpLUTInnerHSpinner.Layout.Row = 3;
            app.CmpLUTInnerHSpinner.Layout.Column = 2;

            % Create CmpLUTOuterG0Label
            app.CmpLUTOuterG0Label = uilabel(app.CmpLUTGrid);
            app.CmpLUTOuterG0Label.Text = 'Dış g0';
            app.CmpLUTOuterG0Label.Layout.Row = 4;
            app.CmpLUTOuterG0Label.Layout.Column = 1;

            % Create CmpLUTOuterG0Spinner
            app.CmpLUTOuterG0Spinner = uispinner(app.CmpLUTGrid);
            app.CmpLUTOuterG0Spinner.Step = 0.01;
            app.CmpLUTOuterG0Spinner.Limits = [0 Inf];
            app.CmpLUTOuterG0Spinner.Tag = 'lut_outer_g0';
            app.CmpLUTOuterG0Spinner.Layout.Row = 4;
            app.CmpLUTOuterG0Spinner.Layout.Column = 2;

            % Create CmpLUTOuterG1Label
            app.CmpLUTOuterG1Label = uilabel(app.CmpLUTGrid);
            app.CmpLUTOuterG1Label.Text = 'Dış g1';
            app.CmpLUTOuterG1Label.Layout.Row = 5;
            app.CmpLUTOuterG1Label.Layout.Column = 1;

            % Create CmpLUTOuterG1Spinner
            app.CmpLUTOuterG1Spinner = uispinner(app.CmpLUTGrid);
            app.CmpLUTOuterG1Spinner.Step = 0.01;
            app.CmpLUTOuterG1Spinner.Limits = [0 Inf];
            app.CmpLUTOuterG1Spinner.Tag = 'lut_outer_g1';
            app.CmpLUTOuterG1Spinner.Layout.Row = 5;
            app.CmpLUTOuterG1Spinner.Layout.Column = 2;

            % Create CmpLUTOuterHLabel
            app.CmpLUTOuterHLabel = uilabel(app.CmpLUTGrid);
            app.CmpLUTOuterHLabel.Text = 'Dış h';
            app.CmpLUTOuterHLabel.Layout.Row = 6;
            app.CmpLUTOuterHLabel.Layout.Column = 1;

            % Create CmpLUTOuterHSpinner
            app.CmpLUTOuterHSpinner = uispinner(app.CmpLUTGrid);
            app.CmpLUTOuterHSpinner.Step = 0.01;
            app.CmpLUTOuterHSpinner.Limits = [0 Inf];
            app.CmpLUTOuterHSpinner.Tag = 'lut_outer_h';
            app.CmpLUTOuterHSpinner.Layout.Row = 6;
            app.CmpLUTOuterHSpinner.Layout.Column = 2;

            % Create CmpLUTRefLimitLabel
            app.CmpLUTRefLimitLabel = uilabel(app.CmpLUTGrid);
            app.CmpLUTRefLimitLabel.Text = 'Açı referans sınırı (rad)';
            app.CmpLUTRefLimitLabel.Layout.Row = 7;
            app.CmpLUTRefLimitLabel.Layout.Column = 1;

            % Create CmpLUTRefLimitSpinner
            app.CmpLUTRefLimitSpinner = uispinner(app.CmpLUTGrid);
            app.CmpLUTRefLimitSpinner.Step = 0.01;
            app.CmpLUTRefLimitSpinner.Limits = [0.01 1.5];
            app.CmpLUTRefLimitSpinner.Tag = 'lut_ref_limit';
            app.CmpLUTRefLimitSpinner.Layout.Row = 7;
            app.CmpLUTRefLimitSpinner.Layout.Column = 2;
            app.CmpLUTRefLimitSpinner.Value = 0.01;

            % Create CmpLUTPointsLabel
            app.CmpLUTPointsLabel = uilabel(app.CmpLUTGrid);
            app.CmpLUTPointsLabel.Text = 'Izgara noktası N';
            app.CmpLUTPointsLabel.Layout.Row = 8;
            app.CmpLUTPointsLabel.Layout.Column = 1;

            % Create CmpLUTPointsSpinner
            app.CmpLUTPointsSpinner = uispinner(app.CmpLUTGrid);
            app.CmpLUTPointsSpinner.Limits = [2 257];
            app.CmpLUTPointsSpinner.RoundFractionalValues = 'on';
            app.CmpLUTPointsSpinner.Tag = 'lut_points';
            app.CmpLUTPointsSpinner.Layout.Row = 8;
            app.CmpLUTPointsSpinner.Layout.Column = 2;
            app.CmpLUTPointsSpinner.Value = 2;

            % Create CmpLUTDefaultsButton
            app.CmpLUTDefaultsButton = uibutton(app.CmpLUTGrid, 'push');
            app.CmpLUTDefaultsButton.ButtonPushedFcn = createCallbackFcn(app, @CmpDefaultsButtonPushed, true);
            app.CmpLUTDefaultsButton.Text = 'Rapor değerleri';
            app.CmpLUTDefaultsButton.Layout.Row = 10;
            app.CmpLUTDefaultsButton.Layout.Column = [1 2];

            % Create CompareRunGrid
            app.CompareRunGrid = uigridlayout(app.CompareGrid);
            app.CompareRunGrid.ColumnWidth = {200, '1x'};
            app.CompareRunGrid.RowHeight = {'1x'};
            app.CompareRunGrid.Padding = [0 0 0 0];
            app.CompareRunGrid.Layout.Row = 2;
            app.CompareRunGrid.Layout.Column = [1 3];

            % Create CompareButton
            app.CompareButton = uibutton(app.CompareRunGrid, 'push');
            app.CompareButton.ButtonPushedFcn = createCallbackFcn(app, @CompareButtonPushed, true);
            app.CompareButton.FontWeight = 'bold';
            app.CompareButton.Text = 'Üçünü karşılaştır';
            app.CompareButton.Layout.Row = 1;
            app.CompareButton.Layout.Column = 1;

            % Create CompareInfoLabel
            app.CompareInfoLabel = uilabel(app.CompareRunGrid);
            app.CompareInfoLabel.WordWrap = 'on';
            app.CompareInfoLabel.Text = '1 m araba konumu basamak yanıtı için denetleyici başarım karşılaştırması. Sistem ve hedef Deney sekmesinden alınır; her kaskad kendi kazançlarıyla Simulink''te koşar.';
            app.CompareInfoLabel.Layout.Row = 1;
            app.CompareInfoLabel.Layout.Column = 2;

            % Create CompareTable
            app.CompareTable = uitable(app.CompareGrid);
            app.CompareTable.ColumnName = {'Denetleyici'; '%OS'; 'tr (s)'; 'ts (s)'; 'ess (m)'; 'max∣u∣ (N)'; 'max∣θ∣ (rad)'; 'Yorum'};
            app.CompareTable.ColumnWidth = {110, 70, 70, 70, 80, 90, 100, '1x'};
            app.CompareTable.RowName = {};
            app.CompareTable.Layout.Row = 3;
            app.CompareTable.Layout.Column = [1 3];

            % Create ComparePosAxes
            app.ComparePosAxes = uiaxes(app.CompareGrid);
            title(app.ComparePosAxes, 'Araba konumu')
            xlabel(app.ComparePosAxes, 'Zaman (s)')
            ylabel(app.ComparePosAxes, 'Araba konumu (m)')
            app.ComparePosAxes.XGrid = 'on';
            app.ComparePosAxes.YGrid = 'on';
            app.ComparePosAxes.Layout.Row = 4;
            app.ComparePosAxes.Layout.Column = 1;

            % Create CompareAngleAxes
            app.CompareAngleAxes = uiaxes(app.CompareGrid);
            title(app.CompareAngleAxes, 'Çubuk açısı')
            xlabel(app.CompareAngleAxes, 'Zaman (s)')
            ylabel(app.CompareAngleAxes, 'Çubuk açısı (rad)')
            app.CompareAngleAxes.XGrid = 'on';
            app.CompareAngleAxes.YGrid = 'on';
            app.CompareAngleAxes.Layout.Row = 4;
            app.CompareAngleAxes.Layout.Column = 2;

            % Create CompareForceAxes
            app.CompareForceAxes = uiaxes(app.CompareGrid);
            title(app.CompareForceAxes, 'Eyleyici kuvveti')
            xlabel(app.CompareForceAxes, 'Zaman (s)')
            ylabel(app.CompareForceAxes, 'Kuvvet (N)')
            app.CompareForceAxes.XGrid = 'on';
            app.CompareForceAxes.YGrid = 'on';
            app.CompareForceAxes.Layout.Row = 4;
            app.CompareForceAxes.Layout.Column = 3;

            % Create FuzzyTab
            app.FuzzyTab = uitab(app.MainTabGroup);
            app.FuzzyTab.Title = 'Bulanık denetleyici';

            % Create FuzzyGrid
            app.FuzzyGrid = uigridlayout(app.FuzzyTab);
            app.FuzzyGrid.ColumnWidth = {'1x', '1x', '1x'};
            app.FuzzyGrid.RowHeight = {28, '1x', '1.3x', 36};
            app.FuzzyGrid.RowSpacing = 6;

            % Create FISDropDown
            app.FISDropDown = uidropdown(app.FuzzyGrid);
            app.FISDropDown.Items = {'İç döngü (açı)', 'Dış döngü (konum)'};
            app.FISDropDown.ItemsData = {'inner', 'outer'};
            app.FISDropDown.ValueChangedFcn = createCallbackFcn(app, @FISDropDownValueChanged, true);
            app.FISDropDown.Layout.Row = 1;
            app.FISDropDown.Layout.Column = 1;
            app.FISDropDown.Value = 'inner';

            % Create FISNoteLabel
            app.FISNoteLabel = uilabel(app.FuzzyGrid);
            app.FISNoteLabel.WordWrap = 'on';
            app.FISNoteLabel.Text = '';
            app.FISNoteLabel.Layout.Row = 1;
            app.FISNoteLabel.Layout.Column = [2 3];

            % Create MF1Axes
            app.MF1Axes = uiaxes(app.FuzzyGrid);
            app.MF1Axes.Layout.Row = 2;
            app.MF1Axes.Layout.Column = 1;

            % Create MF2Axes
            app.MF2Axes = uiaxes(app.FuzzyGrid);
            app.MF2Axes.Layout.Row = 2;
            app.MF2Axes.Layout.Column = 2;

            % Create MF3Axes
            app.MF3Axes = uiaxes(app.FuzzyGrid);
            app.MF3Axes.Layout.Row = 2;
            app.MF3Axes.Layout.Column = 3;

            % Create RuleGrid
            app.RuleGrid = uigridlayout(app.FuzzyGrid);
            app.RuleGrid.ColumnWidth = {'1x', '1x', '1x', '1x', '1x', '1x'};
            app.RuleGrid.RowHeight = {'1x', '1x', '1x', '1x', '1x', '1x'};
            app.RuleGrid.RowSpacing = 2;
            app.RuleGrid.ColumnSpacing = 2;
            app.RuleGrid.Padding = [0 0 0 0];
            app.RuleGrid.Layout.Row = 3;
            app.RuleGrid.Layout.Column = 1;

            % Create SurfaceAxes
            app.SurfaceAxes = uiaxes(app.FuzzyGrid);
            app.SurfaceAxes.Layout.Row = 3;
            app.SurfaceAxes.Layout.Column = [2 3];

            % Create FLCInfoLabel
            app.FLCInfoLabel = uilabel(app.FuzzyGrid);
            app.FLCInfoLabel.VerticalAlignment = 'top';
            app.FLCInfoLabel.WordWrap = 'on';
            app.FLCInfoLabel.Text = '';
            app.FLCInfoLabel.Layout.Row = 4;
            app.FLCInfoLabel.Layout.Column = [1 3];

            % Create LUTTab
            app.LUTTab = uitab(app.MainTabGroup);
            app.LUTTab.Title = 'Arama tablosu';

            % Create LUTGrid
            app.LUTGrid = uigridlayout(app.LUTTab);
            app.LUTGrid.RowHeight = {'1.1x', 30, 36, '1x'};
            app.LUTGrid.RowSpacing = 6;

            % Create InnerLUTAxes
            app.InnerLUTAxes = uiaxes(app.LUTGrid);
            app.InnerLUTAxes.Layout.Row = 1;
            app.InnerLUTAxes.Layout.Column = 1;

            % Create OuterLUTAxes
            app.OuterLUTAxes = uiaxes(app.LUTGrid);
            app.OuterLUTAxes.Layout.Row = 1;
            app.OuterLUTAxes.Layout.Column = 2;

            % Create LUTStudyButton
            app.LUTStudyButton = uibutton(app.LUTGrid, 'push');
            app.LUTStudyButton.ButtonPushedFcn = createCallbackFcn(app, @LUTStudyButtonPushed, true);
            app.LUTStudyButton.Text = 'Çözünürlük çalışmasını çalıştır';
            app.LUTStudyButton.Layout.Row = 2;
            app.LUTStudyButton.Layout.Column = 1;

            % Create LUTStudyLabel
            app.LUTStudyLabel = uilabel(app.LUTGrid);
            app.LUTStudyLabel.WordWrap = 'on';
            app.LUTStudyLabel.Text = 'LUT ızgara çözünürlüğünün FLC izleme hatası ve basamak başarımına etkisi, N = 5, 9, 17, 33, 65 (rapor kazançları, yaklaşık 1 dk).';
            app.LUTStudyLabel.Layout.Row = 2;
            app.LUTStudyLabel.Layout.Column = 2;

            % Create LUTNoteLabel
            app.LUTNoteLabel = uilabel(app.LUTGrid);
            app.LUTNoteLabel.WordWrap = 'on';
            app.LUTNoteLabel.Text = 'Tablolar build_fis_table ile her FIS''in girdi evreninde düzgün N×N ızgara noktalarında evalfis çağrılarak örneklenir. Kaba ızgaralarda (N ≤ 33) döngüler sıfır çevresindeki ilk hücre içinde çalıştığından FLC ile fark büyür; 65×65 ızgara varsayılandır. Izgara N Deney sekmesinde LUT-LUT seçiliyken değiştirilir.';
            app.LUTNoteLabel.Layout.Row = 3;
            app.LUTNoteLabel.Layout.Column = [1 2];

            % Create LUTStudyTable
            app.LUTStudyTable = uitable(app.LUTGrid);
            app.LUTStudyTable.ColumnName = {'N'; 'max∣Δp∣ (m)'; 'max∣Δu∣ (N)'; '%OS'; 'ts (s)'; 'ess (m)'};
            app.LUTStudyTable.RowName = {};
            app.LUTStudyTable.Layout.Row = 4;
            app.LUTStudyTable.Layout.Column = 1;

            % Create LUTStudyImage
            app.LUTStudyImage = uiimage(app.LUTGrid);
            app.LUTStudyImage.Layout.Row = 4;
            app.LUTStudyImage.Layout.Column = 2;

            % Create RobustnessTab
            app.RobustnessTab = uitab(app.MainTabGroup);
            app.RobustnessTab.Title = 'Dayanıklılık';

            % Create RobustnessGrid
            app.RobustnessGrid = uigridlayout(app.RobustnessTab);
            app.RobustnessGrid.RowHeight = {30, 36, 110, '1x'};
            app.RobustnessGrid.RowSpacing = 6;

            % Create RobustnessButton
            app.RobustnessButton = uibutton(app.RobustnessGrid, 'push');
            app.RobustnessButton.ButtonPushedFcn = createCallbackFcn(app, @RobustnessButtonPushed, true);
            app.RobustnessButton.Text = 'Dayanıklılık çalışmasını çalıştır';
            app.RobustnessButton.Layout.Row = 1;
            app.RobustnessButton.Layout.Column = 1;

            % Create RobustnessInfoLabel
            app.RobustnessInfoLabel = uilabel(app.RobustnessGrid);
            app.RobustnessInfoLabel.WordWrap = 'on';
            app.RobustnessInfoLabel.Text = 'Nominal kazançlar değiştirilmeden M, m ve l tek tek ±%20 değiştirilir; sistem oturduktan sonra t = 10 s anında çubuk ucuna 0,2 s süreyle 1 N ve 2 N itme uygulanır (birkaç dakika).';
            app.RobustnessInfoLabel.Layout.Row = 1;
            app.RobustnessInfoLabel.Layout.Column = 2;

            % Create RobustParamsLabel
            app.RobustParamsLabel = uilabel(app.RobustnessGrid);
            app.RobustParamsLabel.WordWrap = 'on';
            app.RobustParamsLabel.FontWeight = 'bold';
            app.RobustParamsLabel.Text = 'Parametre değişimlerine (±%20) karşı dayanıklılık (%OS ve ts [s]).';
            app.RobustParamsLabel.Layout.Row = 2;
            app.RobustParamsLabel.Layout.Column = 1;

            % Create RobustPushLabel
            app.RobustPushLabel = uilabel(app.RobustnessGrid);
            app.RobustPushLabel.WordWrap = 'on';
            app.RobustPushLabel.FontWeight = 'bold';
            app.RobustPushLabel.Text = 't = 10 s''de çubuk ucuna uygulanan itmelere yanıt (en büyük sapma Δp_max [m] ve %2 toparlanma süresi t_rec [s]).';
            app.RobustPushLabel.Layout.Row = 2;
            app.RobustPushLabel.Layout.Column = 2;

            % Create RobustParamsTable
            app.RobustParamsTable = uitable(app.RobustnessGrid);
            app.RobustParamsTable.ColumnName = {'Senaryo'; 'PID %OS'; 'PID ts'; 'FLC %OS'; 'FLC ts'; 'LUT %OS'; 'LUT ts'};
            app.RobustParamsTable.RowName = {};
            app.RobustParamsTable.Layout.Row = [3 4];
            app.RobustParamsTable.Layout.Column = 1;

            % Create RobustPushTable
            app.RobustPushTable = uitable(app.RobustnessGrid);
            app.RobustPushTable.ColumnName = {'İtme'; 'PID Δp_max'; 'PID t_rec'; 'FLC Δp_max'; 'FLC t_rec'; 'LUT Δp_max'; 'LUT t_rec'};
            app.RobustPushTable.RowName = {};
            app.RobustPushTable.Layout.Row = 3;
            app.RobustPushTable.Layout.Column = 2;

            % Create PushResponseImage
            app.PushResponseImage = uiimage(app.RobustnessGrid);
            app.PushResponseImage.Layout.Row = 4;
            app.PushResponseImage.Layout.Column = 2;

            % Create ModelTab
            app.ModelTab = uitab(app.MainTabGroup);
            app.ModelTab.Title = 'Model';

            % Create ModelGrid
            app.ModelGrid = uigridlayout(app.ModelTab);
            app.ModelGrid.ColumnWidth = {'1.5x', '1x'};

            % Create OpenLoopPositionAxes
            app.OpenLoopPositionAxes = uiaxes(app.ModelGrid);
            title(app.OpenLoopPositionAxes, 'Kontrolsüz sistemin açık çevrim yanıtı')
            xlabel(app.OpenLoopPositionAxes, 'Zaman (s)')
            ylabel(app.OpenLoopPositionAxes, 'Araba konumu (m)')
            app.OpenLoopPositionAxes.XGrid = 'on';
            app.OpenLoopPositionAxes.YGrid = 'on';
            app.OpenLoopPositionAxes.Layout.Row = 1;
            app.OpenLoopPositionAxes.Layout.Column = 1;

            % Create OpenLoopAngleAxes
            app.OpenLoopAngleAxes = uiaxes(app.ModelGrid);
            xlabel(app.OpenLoopAngleAxes, 'Zaman (s)')
            ylabel(app.OpenLoopAngleAxes, 'Çubuk açısı (rad)')
            app.OpenLoopAngleAxes.XGrid = 'on';
            app.OpenLoopAngleAxes.YGrid = 'on';
            app.OpenLoopAngleAxes.Layout.Row = 2;
            app.OpenLoopAngleAxes.Layout.Column = 1;

            % Create ModelSideGrid
            app.ModelSideGrid = uigridlayout(app.ModelGrid);
            app.ModelSideGrid.ColumnWidth = {'1x'};
            app.ModelSideGrid.RowHeight = {30, 190, '1x'};
            app.ModelSideGrid.RowSpacing = 8;
            app.ModelSideGrid.Padding = [0 0 0 0];
            app.ModelSideGrid.Layout.Row = [1 2];
            app.ModelSideGrid.Layout.Column = 2;

            % Create OpenLoopButton
            app.OpenLoopButton = uibutton(app.ModelSideGrid, 'push');
            app.OpenLoopButton.ButtonPushedFcn = createCallbackFcn(app, @OpenLoopButtonPushed, true);
            app.OpenLoopButton.Text = 'Kontrolsüz yanıtı çalıştır (1 N kuvvet basamağı)';
            app.OpenLoopButton.Layout.Row = 1;
            app.OpenLoopButton.Layout.Column = 1;

            % Create ModelTable
            app.ModelTable = uitable(app.ModelSideGrid);
            app.ModelTable.ColumnName = {'Doğrusallaştırılmış model'; 'Değer'};
            app.ModelTable.ColumnWidth = {'1x', 130};
            app.ModelTable.RowName = {};
            app.ModelTable.Layout.Row = 2;
            app.ModelTable.Layout.Column = 1;

            % Create ModelNoteLabel
            app.ModelNoteLabel = uilabel(app.ModelSideGrid);
            app.ModelNoteLabel.VerticalAlignment = 'top';
            app.ModelNoteLabel.WordWrap = 'on';
            app.ModelNoteLabel.Text = {'Dik denge noktası etrafında doğrusallaştırılmış modelin A matrisi özdeğerleri; nominal parametrelerde λ1,2 = 0, λ3 = +4,427 rad/s, λ4 = −4,427 rad/s.'; ''; 'Sağ yarı düzlemdeki kutup sistemin açık çevrimde kararsız olduğunu gösterir: kuvvet basamağında çubuk açısı büyüyerek |θ| > π/2 sınırını aşar ve izleme bloğu benzetimi düşme bayrağıyla durdurur.'; ''; 'Çubuk açısından araba konumuna geçişte z = √(3g/(4l)) konumunda bir sağ yarı düzlem sıfırı bulunur; bu minimum faz olmayan davranış nedeniyle araba hedefe ilerlemeden önce kısa süre ters yöne gider.'; ''; 'Üçünü karşılaştır bu grafikleri karşılaştırmanın kontrolsüz koşusuyla da doldurur.'};
            app.ModelNoteLabel.Layout.Row = 3;
            app.ModelNoteLabel.Layout.Column = 1;

            % Show the figure after all components are created
            app.UIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = pendulum_app

            % Create UIFigure and components
            createComponents(app)

            % Register the app with App Designer
            registerApp(app, app.UIFigure)

            % Execute the startup function
            runStartupFcn(app, @startupFcn)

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
