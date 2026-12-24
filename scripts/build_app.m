function out_file = build_app(source_file, out_file)
% Builds an App Designer file (.mlapp) from an app class kept as plain text in
% the layout App Designer R2026b generates. The .mlapp runs the source code as
% it is (with the class renamed to the file name) and opens in App Designer
% with its components, callbacks and other code editable. Each component in
% the saved figure is created by running its block of createComponents, so
% the design view matches the code.
%
% Source layout (indentation is free but must be consistent; the four marker
% comments and the "% Create" comments are required exactly as written):
%
%   classdef <Name> < matlab.apps.AppBase
%
%       % Properties that correspond to app components
%       properties (Access = public)
%           UIFigure    matlab.ui.Figure
%           <CodeName>  <component class>
%       end
%
%       <user properties and methods blocks, kept as written>
%
%       % Callbacks that handle component events
%       methods (Access = private)
%
%           % Code that executes after component creation
%           function startupFcn(app)          (optional; or (app, <inputs>))
%               ...
%           end
%
%           % <Event> function: <CodeName>
%           function <CallbackName>(app, event)
%               ...
%           end
%       end
%
%       % Component initialization
%       methods (Access = private)
%
%           % Create UIFigure and components
%           function createComponents(app)
%
%               % Create UIFigure and hide until all components are created
%               app.UIFigure = uifigure('Visible', 'off');
%               app.UIFigure.<Prop> = <value>;
%
%               % Create <CodeName>
%               app.<CodeName> = <ui function>(app.<ParentCodeName>, ...);
%               app.<CodeName>.<Prop> = <value>;
%               app.<CodeName>.<CallbackProp> = createCallbackFcn(app, @<CallbackName>, true);
%               title(app.<CodeName>, '<text>')   (also xlabel, ylabel, zlabel)
%
%               % Show the figure after all components are created
%               app.UIFigure.Visible = 'on';
%           end
%       end
%
%       % App creation and deletion
%       methods (Access = public)
%
%           % Construct app
%           function app = <Name>(varargin)
%
%               % Create UIFigure and components
%               createComponents(app)
%
%               % Register the app with App Designer
%               registerApp(app, app.UIFigure)
%
%               % Execute the startup function
%               runStartupFcn(app, @startupFcn)
%                 (with inputs: runStartupFcn(app, @(app)startupFcn(app, varargin{:})))
%
%               if nargout == 0
%                   clear app
%               end
%           end
%
%           % Code that executes before app deletion
%           function delete(app)
%
%               % Delete UIFigure when app is deleted
%               delete(app.UIFigure)
%           end
%       end
%   end
%
% The component properties block lists exactly the components that have a
% "% Create" block; user properties go in their own blocks after it. The user
% blocks between the component properties and the callbacks block are App
% Designer's editable section. The callbacks block holds only the startup
% function and functions assigned with createCallbackFcn, written without
% outputs. A component block may only set properties of its own component,
% one statement per line, and must not use images, context menus or component
% groups. App Designer rewrites everything outside the editable section, the
% startup function and the callback bodies when the app is saved there.
arguments
    source_file (1,1) string = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'app', 'pendulum_app.m')
    out_file (1,1) string = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'pendulum_app.mlapp')
end
lines = splitlines(string(regexprep(fileread(source_file), '\r\n?', newline)));
class_name = regexp(lines(1), '^classdef\s+(\w+)\s*<\s*matlab\.apps\.AppBase', 'tokens', 'once');
if isempty(class_name)
    layout_error(source_file, 'first line is not "classdef <Name> < matlab.apps.AppBase"');
end

props = marker_line(lines, '% Properties that correspond to app components', source_file);
callbacks = find(strip(lines) == "% Callbacks that handle component events", 1);
init = marker_line(lines, '% Component initialization', source_file);
creation = marker_line(lines, '% App creation and deletion', source_file);

user_end = init - 1;
if ~isempty(callbacks)
    user_end = callbacks - 1;
end
props_end = block_end(lines, props + 1);
declared = strip(lines(props + 2:props_end - 1));
declared = extractBefore(declared(declared ~= "") + " ", " ");
editable = lines(props_end + 1:user_end);
filled = find(strip(editable) ~= "");
editable = editable(min(filled):max(filled));

cc = find(~cellfun(@isempty, regexp(lines(init:creation), '^\s*function\s+createComponents\(app\)\s*$', 'once')), 1) + init - 1;
if isempty(cc)
    layout_error(source_file, 'no createComponents(app) function');
end
body = lines(cc + 1:block_end(lines, cc) - 1);
starts = find(~cellfun(@isempty, regexp(body, '^\s*% Create \w+', 'once')));
stop = find(strip(body) == "% Show the figure after all components are created", 1);
if isempty(starts) || isempty(stop)
    layout_error(source_file, 'createComponents has no "% Create" blocks or no "% Show the figure" line');
end
bounds = [starts; stop];
app = struct();
for b = 1:numel(starts)
    name = regexp(body(starts(b)), '% Create (\w+)', 'tokens', 'once');
    code = strip(body(starts(b) + 1:bounds(b + 1) - 1));
    code = code(code ~= "")';
    if isempty(code) || ~startsWith(code(1), "app." + name + " = ")
        layout_error(source_file, "block ""% Create " + name + """ does not start with app." + name + " = ...");
    end
    % The saved figure holds callback names; the code text holds the handles.
    code = regexprep(code, 'createCallbackFcn\(app,\s*@(\w+),\s*(true|false)\)', '''$1''');
    app = run_block(app, code);
    if b == 1
        fig = app.(name);
        cleanup = onCleanup(@() delete(fig)); %#ok<NASGU>
    end

    design_code = regexprep(code, "app\." + name + "(?!\w)", 'app.ad_CODENAME_ad');
    parent = regexp(code(1), '^app\.\w+ = [\w.]+\(app\.(\w+)', 'tokens', 'once');
    if ~isempty(parent)
        design_code = regexprep(design_code, "app\." + parent + "(?!\w)", 'app.ad_PARENTCODENAME_ad');
    end
    component = app.(name);
    dtp = struct('CodeName', char(name), 'GroupId', '', 'ComponentCode', {cellstr(design_code')});
    if isprop(component, 'Icon') || isprop(component, 'ImageSource')
        dtp.ImageRelativePath = '';
    end
    addprop(component, 'DesignTimeProperties');
    component.DesignTimeProperties = dtp;
end
% App Designer regenerates the component properties block from the figure, so
% anything else declared there would be lost.
mismatch = setxor(declared, string(fieldnames(app)));
if ~isempty(mismatch)
    layout_error(source_file, "component properties without a ""% Create"" block or the reverse: " + strjoin(mismatch, ", "));
end

startup_name = regexp(strjoin(lines(creation:end), newline), ...
    'runStartupFcn\(app,\s*@(?:\(app\)\s*)?(\w+)', 'tokens', 'once');
used = regexp(strjoin(body, newline), 'createCallbackFcn\(app,\s*@(\w+)', 'tokens');
used = string([used{:}]);
cb_names = {};
cb_code = {};
startup = [];
inputs = '';
if ~isempty(callbacks)
    for k = callbacks + 2:block_end(lines, callbacks + 1) - 1
        if ~startsWith(strip(lines(k)), "function ")
            continue
        end
        % App Designer rewrites every other function here as "name(app, event)".
        fn = regexp(lines(k), '^\s*function\s+(\w+)\s*\(([^)]*)\)\s*$', 'tokens', 'once');
        if isempty(fn) || ~(isequal(fn(1), startup_name) || ismember(fn(1), used))
            layout_error(source_file, "the callbacks block holds a function that is neither the startup function nor a component callback: " + strip(lines(k)));
        end
        fn_code = cellstr(lines(k + 1:block_end(lines, k) - 1))';
        if isequal(fn(1), startup_name)
            startup = struct('Name', char(fn(1)), 'Code', {fn_code});
            inputs = char(strip(regexprep(fn(2), '^\s*app\s*,?', '')));
        else
            cb_names{end + 1} = char(fn(1)); %#ok<AGROW>
            cb_code{end + 1} = fn_code; %#ok<AGROW>
        end
    end
end

out_file = char(out_file);
code_text = regexprep(char(strjoin(lines, newline)), '\s+$', '');
exporter = appdesigner.internal.serialization.converter.MLAPPExporter(out_file, struct('originalName', char(class_name)));
serializer = appdesigner.internal.serialization.MLAPPSerializer(out_file, fig);
serializer.MatlabCodeText = exporter.getGeneratedCode(code_text);
serializer.EditableSectionCode = cellstr(editable)';
serializer.Callbacks = struct('Name', cb_names, 'Code', cb_code);
serializer.StartupCallback = startup;
serializer.InputParameters = inputs;
serializer.OverwriteTargetFile = true;
serializer.save();
end

function k = marker_line(lines, text, source_file)
k = find(strip(lines) == text, 1);
if isempty(k)
    layout_error(source_file, "missing """ + text + """");
end
end

function k = block_end(lines, start)
% The "end" of a block is the first one indented like the line opening it.
indent = regexp(lines(start), '^\s*', 'match', 'once');
k = start + find(strip(lines(start + 1:end), 'right') == indent + "end", 1);
end

function app = run_block(app, code)
for statement = code
    eval(statement);
end
end

function layout_error(source_file, what)
error('pendulum:appLayout', 'The app source %s is not in the App Designer layout: %s.', source_file, what);
end
