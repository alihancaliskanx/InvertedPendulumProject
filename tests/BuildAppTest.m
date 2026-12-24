classdef BuildAppTest < matlab.unittest.TestCase

    properties
        Folder
        File
    end

    methods (TestClassSetup)
        function buildFixture(tc)
            add_project_paths();
            tc.Folder = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            source = fullfile(fileparts(mfilename('fullpath')), 'fixtures', 'fixture_app.m');
            tc.File = build_app(source, fullfile(tc.Folder, 'fixture_app_built.mlapp'));
        end
    end

    methods (Test)
        function writesMlappPackage(tc)
            tc.verifyEqual(string(tc.File), string(fullfile(tc.Folder, 'fixture_app_built.mlapp')));
            unpacked = fullfile(tc.Folder, 'unpacked');
            files = erase(string(unzip(tc.File, unpacked)), string(unpacked) + filesep);
            tc.verifyTrue(all(ismember(["matlab/document.xml" "appdesigner/appModel.mat"], files)));

            doc = fileread(fullfile(unpacked, 'matlab', 'document.xml'));
            tc.verifyEqual(string(regexp(doc, 'classdef (\w+) <', 'tokens', 'once')), "fixture_app_built");
            tc.verifyTrue(contains(doc, 'function app = fixture_app_built(varargin)'));
            tc.verifyTrue(contains(doc, 'createCallbackFcn(app, @AddButtonPushed, true)'));
        end

        function appDesignerLoadsComponentsAndCode(tc)
            data = BuildAppTest.loadInAppDesigner(tc, tc.File);

            names = BuildAppTest.codeNames(data.ComponentData);
            tc.verifyEqual(sort(names), sort(["UIFigure" "GridLayout" "TabGroup" "PlotTab" "UIAxes" ...
                "TableTab" "UITable" "GainEditFieldLabel" "GainEditField" "ModeDropDownLabel" ...
                "ModeDropDown" "AddButton" "ResetButton" "StatusLabel"]));
            tabs = data.ComponentData.Children(1).Children(1).Children;
            tc.verifyEqual(arrayfun(@(c) string(c.PropertyValues.CodeName), tabs), ["PlotTab" "TableTab"]);

            code = data.CodeData;
            tc.verifyEqual(string({code.Callbacks.Name}), ...
                ["GainEditFieldValueChanged" "AddButtonPushed" "ResetButtonPushed"]);
            tc.verifyEqual(string(code.Callbacks(2).Code), ...
                ["            app.Count = app.Count + 1;"
                "            app.UITable.Data = [app.UITable.Data; app.Count app.GainEditField.Value];"
                "            refreshStatus(app);"]');
            tc.verifyEqual(string(code.StartupFcn.Name), "startupFcn");
            tc.verifyEqual(string(code.InputParameters), "varargin");
            editable = string(code.EditableSectionCode);
            tc.verifyEqual(editable([1 end]), ["    properties (Access = private)" "    end"]);
            tc.verifyTrue(any(editable == "        Count = 0 % Rows added to the table"));
            tc.verifyTrue(any(editable == "        function refreshStatus(app)"));
        end

        function componentsCarryDesignTimeCode(tc)
            deserializer = appdesigner.internal.serialization.SerializationFactory.createDeserializer(tc.File);
            appData = deserializer.getAppData();
            fig = appdesigner.internal.serialization.util.ComponentProvider.instance().getUIFigure(tc.File);
            tc.addTeardown(@() delete(fig));

            ax = findall(fig, 'Type', 'axes');
            tc.verifyEqual(string(ax.Title.String), "Response");
            tc.verifyEqual(ax.DesignTimeProperties.ComponentCode(1:2), ...
                {'app.ad_CODENAME_ad = uiaxes(app.ad_PARENTCODENAME_ad);'; 'title(app.ad_CODENAME_ad, ''Response'')'});
            add = findall(fig, 'Type', 'uibutton', 'Text', 'Add');
            tc.verifyEqual(add.ButtonPushedFcn, 'AddButtonPushed');
            tc.verifyTrue(ismember('app.ad_CODENAME_ad.ButtonPushedFcn = ''AddButtonPushed'';', ...
                add.DesignTimeProperties.ComponentCode));
            tc.verifyEqual(add.DesignTimeProperties.ImageRelativePath, '');
            tc.verifyEqual(appData.components.UIFigure.Visible, matlab.lang.OnOffSwitchState.off);

            % App Designer regenerates each component's code from the saved
            % figure; for the fixture it must add nothing the source lacks.
            [~, regenerated] = BuildAppTest.codeDrift(fig);
            tc.verifyEmpty(regenerated);
        end

        function builtAppRuns(tc)
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(tc.Folder));
            app = fixture_app_built('off');
            tc.addTeardown(@() delete(app));

            tc.verifyClass(app.UITable, 'matlab.ui.control.Table');
            tc.verifyEqual(string(app.StatusLabel.Text), "Linear: 0 rows, gain 1");

            app.GainEditField.Value = 2;
            app.GainEditField.ValueChangedFcn(app.GainEditField, []);
            tc.verifyEqual(numel(app.UIAxes.Children), 1);
            app.AddButton.ButtonPushedFcn(app.AddButton, []);
            app.AddButton.ButtonPushedFcn(app.AddButton, []);
            tc.verifyEqual(app.UITable.Data, [1 2; 2 2]);
            tc.verifyEqual(string(app.StatusLabel.Text), "Linear: 2 rows, gain 2");
            app.ResetButton.ButtonPushedFcn(app.ResetButton, []);
            tc.verifyEmpty(app.UITable.Data);
        end

        function rejectsOtherLayouts(tc)
            fixture = fileread(fullfile(fileparts(mfilename('fullpath')), 'fixtures', 'fixture_app.m'));
            sources = {
                sprintf('function y = not_an_app(x)\ny = x;\nend\n')
                strrep(fixture, ['        UIFigure            matlab.ui.Figure' newline], ...
                    ['        UIFigure            matlab.ui.Figure' newline '        Total  double' newline])
                strrep(fixture, '        % Value changed function: GainEditField', ...
                    sprintf('        function out = helper(app)\n            out = 1;\n        end\n\n        %% Value changed function: GainEditField'))};
            for k = 1:numel(sources)
                source = fullfile(tc.Folder, sprintf('variant%d.m', k));
                writelines(sources{k}, source);
                tc.verifyNotEqual(sources{k}, fixture);
                tc.verifyError(@() build_app(source, fullfile(tc.Folder, 'variant.mlapp')), 'pendulum:appLayout');
            end
        end

        function deliveredAppMatchesSource(tc)
            root = fileparts(fileparts(mfilename('fullpath')));
            delivered = fullfile(root, 'pendulum_app.mlapp');
            source = fullfile(root, 'app', 'pendulum_app.m');
            tc.assumeTrue(isfile(delivered) && isfile(source), 'pendulum_app.mlapp or app/pendulum_app.m is missing');
            unpacked = fullfile(tc.Folder, 'delivered');
            unzip(delivered, unpacked);
            code = extractBetween(fileread(fullfile(unpacked, 'matlab', 'document.xml')), '<![CDATA[', ']]>');
            expected = regexprep(regexprep(fileread(source), '\r\n?', newline), '\s+$', '');
            tc.verifyEqual(code{1}, expected, 'pendulum_app.mlapp is out of date; run build_app');
        end

        function projectAppLoadsInAppDesigner(tc)
            source = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'app', 'pendulum_app.m');
            tc.assumeTrue(isfile(source), 'app/pendulum_app.m is missing');
            file = build_app(source, fullfile(tc.Folder, 'pendulum_app.mlapp'));
            data = BuildAppTest.loadInAppDesigner(tc, file);
            tc.verifyNotEmpty(data.ComponentData.Children);

            deserializer = appdesigner.internal.serialization.SerializationFactory.createDeserializer(file);
            deserializer.getAppData();
            fig = appdesigner.internal.serialization.util.ComponentProvider.instance().getUIFigure(file);
            tc.addTeardown(@() delete(fig));
            [dropped, regenerated] = BuildAppTest.codeDrift(fig);
            tc.log(1, sprintf('Source lines App Designer does not generate (defaults or lost on save):\n%s', strjoin(dropped, newline)));
            tc.log(1, sprintf('Lines App Designer generates that the source lacks:\n%s', strjoin(regenerated, newline)));
        end
    end

    methods (Static, Access = private)
        function data = loadInAppDesigner(tc, file)
            % The App Designer window calls loadApp to open a file; it also caches
            % the loaded figure, which is released here. App Designer fills the
            % component adapter map at startup, and loadApp alone does not.
            appdesigner.internal.application.getComponentAdapterMap();
            [outcome, data] = appdesigner.internal.application.loadApp(file);
            fig = appdesigner.internal.serialization.util.ComponentProvider.instance().getUIFigure(file);
            tc.addTeardown(@() delete(fig));
            tc.assertEqual(outcome, struct('Status', 'success'));
            tc.verifyEmpty(data.ErroredComponents.CodeNames);
        end

        function [dropped, regenerated] = codeDrift(fig)
            % Compares the saved component code with the code App Designer
            % generates from the same components when it saves the app.
            adapters = appdesigner.internal.application.getComponentAdapterMap();
            generator = appdesigner.internal.codegeneration.ComponentCodeGenerator();
            dropped = strings(1, 0);
            regenerated = strings(1, 0);
            for c = findall(fig, '-property', 'DesignTimeProperties')'
                saved = c.DesignTimeProperties.ComponentCode;
                generated = generator.getComponentGenerationCode(c, feval(adapters(class(c))), ...
                    'Standard', fig.Theme.BaseColorStyle);
                label = string(c.DesignTimeProperties.CodeName) + ": ";
                dropped = [dropped label + string(setdiff(saved, generated))']; %#ok<AGROW>
                regenerated = [regenerated label + string(setdiff(generated, saved))']; %#ok<AGROW>
            end
        end

        function names = codeNames(node)
            names = string(node.PropertyValues.CodeName);
            for k = 1:numel(node.Children)
                names = [names BuildAppTest.codeNames(node.Children(k))]; %#ok<AGROW>
            end
        end
    end
end
