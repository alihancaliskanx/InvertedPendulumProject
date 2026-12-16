function created = scaffold_project()
% Creates the FIS and model files that do not exist yet. Existing files are
% never touched, so edits made in Simulink or Fuzzy Logic Designer survive.
root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
fis_dir = fullfile(root, 'fis');
module_dir = fullfile(root, 'models', 'modules');
if ~isfolder(fis_dir)
    mkdir(fis_dir);
end
if ~isfolder(module_dir)
    mkdir(module_dir);
end
add_project_paths();

created = strings(0, 1);
fis_files = {
    'linear_angle.fis', @build_lecture9_fis
    'linear_position.fis', @build_position_fis
    };
for k = 1:size(fis_files, 1)
    fis_file = fullfile(fis_dir, fis_files{k, 1});
    if ~isfile(fis_file)
        writeFIS(fis_files{k, 2}(), fis_file);
        created(end+1) = fis_file;
    end
end

modules = {
    'linear_plant', @make_linear_plant
    'fuzzy_angle', @make_fuzzy_angle
    'actuator', @make_actuator
    'disturbance', @make_disturbance
    'reference', @make_reference
    'open_loop', @make_open_loop
    'monitor', @make_monitor
    'fuzzy_cascade', @(sys) make_cascade(sys, "fuzzy")
    'pid_cascade', @(sys) make_cascade(sys, "pid")
    'lut_cascade', @(sys) make_cascade(sys, "lut")
    };
for k = 1:size(modules, 1)
    file = fullfile(module_dir, [modules{k, 1} '.slx']);
    if ~isfile(file)
        build_diagram(modules{k, 1}, 'Subsystem', modules{k, 2}, file);
        created(end+1) = file;
    end
end

harness = fullfile(root, 'models', 'pendulum_sim.slx');
if ~isfile(harness)
    build_diagram('pendulum_sim', 'Model', @make_harness, harness);
    created(end+1) = harness;
end
end

function build_diagram(name, type, fill, file)
new_system(name, type);
fill(name);
Simulink.BlockDiagram.arrangeSystem(name);
save_system(name, file);
close_system(name, 0);
end

function make_linear_plant(sys)
add_block('simulink/Ports & Subsystems/In1', [sys '/u_act']);
add_block('simulink/Ports & Subsystems/In1', [sys '/Fd']);
add_block('simulink/Sources/Constant', [sys '/prm'], 'Value', 'plant_prm');
add_block('simulink/User-Defined Functions/MATLAB Function', [sys '/dynamics']);
chart = find(sfroot, '-isa', 'Stateflow.EMChart', 'Path', [sys '/dynamics']);
chart.Script = sprintf(['function dstate = dynamics(state, u_act, fd, prm)\n' ...
    'dstate = linear_pendulum_dynamics(state, u_act, fd, prm);\n']);
add_block('simulink/Continuous/Integrator', [sys '/integrator'], 'InitialCondition', 'x0');
add_block('simulink/Ports & Subsystems/Out1', [sys '/state']);
connect(sys, {
    'integrator/1', 'dynamics/1'
    'u_act/1', 'dynamics/2'
    'Fd/1', 'dynamics/3'
    'prm/1', 'dynamics/4'
    'dynamics/1', 'integrator/1'
    'integrator/1', 'state/1'
    });
end

function make_fuzzy_angle(sys)
add_block('simulink/Ports & Subsystems/In1', [sys '/state']);
add_block('simulink/Ports & Subsystems/In1', [sys '/pos_ref']);
add_block('simulink/Sinks/Terminator', [sys '/unused_pos_ref']);
selector = {'IndexOptions', 'Index vector (dialog)', 'InputPortWidth', '4'};
add_block('simulink/Signal Routing/Selector', [sys '/angle'], selector{:}, 'Indices', '3');
add_block('simulink/Signal Routing/Selector', [sys '/angle_dot'], selector{:}, 'Indices', '4');
add_block('simulink/Sources/Constant', [sys '/ref_value'], 'Value', '0');
add_block('simulink/Math Operations/Sum', [sys '/error'], 'Inputs', '+-');
% With a constant reference, de/dt = -d(angle)/dt; using the state avoids a
% noisy Derivative block.
add_block('simulink/Math Operations/Gain', [sys '/change_in_error'], 'Gain', '-1');
add_block('simulink/Math Operations/Gain', [sys '/g0'], 'Gain', 'ctrl.g0');
add_block('simulink/Math Operations/Gain', [sys '/g1'], 'Gain', 'ctrl.g1');
add_block('simulink/Signal Routing/Mux', [sys '/inputs'], 'Inputs', '2');
load_system('fuzblock');
flc = find_system('fuzblock', 'SearchDepth', 1, 'Regexp', 'on', 'Name', '^Fuzzy Logic\s+Controller$');
% Interpreted execution is about ten times slower, too slow for a paced
% real-time run.
add_block(flc{1}, [sys '/fuzzy_controller'], 'FIS', 'fis_inner', 'OutOfRangeInputValueMessage', 'none', ...
    'SimulateUsing', 'Code generation');
add_block('simulink/Math Operations/Gain', [sys '/h'], 'Gain', 'ctrl.h');
add_block('simulink/Ports & Subsystems/Out1', [sys '/u_cmd']);
add_block('simulink/Ports & Subsystems/Out1', [sys '/ref']);
connect(sys, {
    'state/1', 'angle/1'
    'state/1', 'angle_dot/1'
    'pos_ref/1', 'unused_pos_ref/1'
    'ref_value/1', 'error/1'
    'angle/1', 'error/2'
    'angle_dot/1', 'change_in_error/1'
    'error/1', 'g0/1'
    'change_in_error/1', 'g1/1'
    'g0/1', 'inputs/1'
    'g1/1', 'inputs/2'
    'inputs/1', 'fuzzy_controller/1'
    'fuzzy_controller/1', 'h/1'
    'h/1', 'u_cmd/1'
    'ref_value/1', 'ref/1'
    });
end

function make_cascade(sys, law)
% Outer loop: the position error and its change give the angle reference.
% Inner loop: the angle error and its change give the force command. The
% cascades differ only in the law that maps each error pair to its output.
add_block('simulink/Ports & Subsystems/In1', [sys '/state']);
add_block('simulink/Ports & Subsystems/In1', [sys '/pos_ref']);
selector = {'IndexOptions', 'Index vector (dialog)', 'InputPortWidth', '4'};
names = {'pos', 'pos_dot', 'angle', 'angle_dot'};
for k = 1:4
    add_block('simulink/Signal Routing/Selector', [sys '/' names{k}], selector{:}, 'Indices', num2str(k));
end
add_block('simulink/Math Operations/Sum', [sys '/position_error'], 'Inputs', '+-');
add_block('simulink/Math Operations/Gain', [sys '/change_in_position_error'], 'Gain', '-1');
outer = add_law(sys, law, "outer");
add_block('simulink/Discontinuities/Saturation', [sys '/ref_limit'], ...
    'UpperLimit', 'ctrl_outer.ref_limit', 'LowerLimit', '-ctrl_outer.ref_limit');
add_block('simulink/Math Operations/Sum', [sys '/error'], 'Inputs', '+-');
add_block('simulink/Math Operations/Gain', [sys '/change_in_error'], 'Gain', '-1');
inner = add_law(sys, law, "inner");
add_block('simulink/Ports & Subsystems/Out1', [sys '/u_cmd']);
add_block('simulink/Ports & Subsystems/Out1', [sys '/ref']);
connect(sys, [
    {'state/1', 'pos/1'
    'state/1', 'pos_dot/1'
    'state/1', 'angle/1'
    'state/1', 'angle_dot/1'
    'pos_ref/1', 'position_error/1'
    'pos/1', 'position_error/2'
    'pos_dot/1', 'change_in_position_error/1'}
    feed('position_error/1', outer.e)
    feed('change_in_position_error/1', outer.de)
    {outer.out, 'ref_limit/1'
    'ref_limit/1', 'error/1'
    'angle/1', 'error/2'
    'angle_dot/1', 'change_in_error/1'}
    feed('error/1', inner.e)
    feed('change_in_error/1', inner.de)
    {inner.out, 'u_cmd/1'
    'ref_limit/1', 'ref/1'}
    ]);
end

function ports = add_law(sys, law, loop)
% Adds the blocks that map one loop's error and change of error to its output.
% Returns the ports the error (e) and its change (de) feed and the output port.
p = [char(loop) '_'];
switch law
    case {"fuzzy", "lut"}
        if loop == "outer"
            scale = 'ctrl_outer';
        else
            scale = 'ctrl';
        end
        add_block('simulink/Math Operations/Gain', [sys '/' p 'g0'], 'Gain', [scale '.g0']);
        add_block('simulink/Math Operations/Gain', [sys '/' p 'g1'], 'Gain', [scale '.g1']);
        add_block('simulink/Math Operations/Gain', [sys '/' p 'h'], 'Gain', [scale '.h']);
        if law == "fuzzy"
            add_block('simulink/Signal Routing/Mux', [sys '/' p 'inputs'], 'Inputs', '2');
            load_system('fuzblock');
            flc = find_system('fuzblock', 'SearchDepth', 1, 'Regexp', 'on', 'Name', '^Fuzzy Logic\s+Controller$');
            % Interpreted execution is about ten times slower, too slow for a
            % paced real-time run.
            add_block(flc{1}, [sys '/' p 'controller'], 'FIS', ['fis_' char(loop)], ...
                'OutOfRangeInputValueMessage', 'none', 'SimulateUsing', 'Code generation');
            connect(sys, {
                [p 'g0/1'], [p 'inputs/1']
                [p 'g1/1'], [p 'inputs/2']
                [p 'inputs/1'], [p 'controller/1']
                [p 'controller/1'], [p 'h/1']
                });
        else
            % Clipping matches the Fuzzy Logic Controller block, which limits
            % out-of-range inputs to the input ranges.
            lut = ['lut_' char(loop)];
            add_block('simulink/Lookup Tables/2-D Lookup Table', [sys '/' p 'table'], ...
                'Table', [lut '.table'], 'BreakpointsForDimension1', [lut '.bp1'], ...
                'BreakpointsForDimension2', [lut '.bp2'], 'ExtrapMethod', 'Clip');
            connect(sys, {
                [p 'g0/1'], [p 'table/1']
                [p 'g1/1'], [p 'table/2']
                [p 'table/1'], [p 'h/1']
                });
        end
        ports = struct('e', {{[p 'g0/1']}}, 'de', {{[p 'g1/1']}}, 'out', [p 'h/1']);
    case "pid"
        gains = ['pid.' char(loop)];
        add_block('simulink/Math Operations/Gain', [sys '/' p 'kp'], 'Gain', [gains '.kp']);
        add_block('simulink/Continuous/Integrator', [sys '/' p 'integral']);
        add_block('simulink/Math Operations/Gain', [sys '/' p 'ki'], 'Gain', [gains '.ki']);
        add_block('simulink/Math Operations/Gain', [sys '/' p 'kd'], 'Gain', [gains '.kd']);
        add_block('simulink/Math Operations/Sum', [sys '/' p 'pid'], 'Inputs', '+++');
        connect(sys, {
            [p 'integral/1'], [p 'ki/1']
            [p 'kp/1'], [p 'pid/1']
            [p 'ki/1'], [p 'pid/2']
            [p 'kd/1'], [p 'pid/3']
            });
        ports = struct('e', {{[p 'kp/1'], [p 'integral/1']}}, 'de', {{[p 'kd/1']}}, 'out', [p 'pid/1']);
        if loop == "inner"
            % A rod that should lean further right needs the cart pushed left,
            % the same sign as the Lecture 9 rule table.
            add_block('simulink/Math Operations/Gain', [sys '/force_direction'], 'Gain', '-1');
            connect(sys, {[p 'pid/1'], 'force_direction/1'});
            ports.out = 'force_direction/1';
        end
end
end

function pairs = feed(src, dsts)
pairs = [repmat({src}, numel(dsts), 1), dsts(:)];
end

function make_actuator(sys)
add_block('simulink/Ports & Subsystems/In1', [sys '/u_cmd']);
add_block('simulink/Discontinuities/Saturation', [sys '/limit'], ...
    'UpperLimit', 'act.limit', 'LowerLimit', '-act.limit');
add_block('simulink/Continuous/Transfer Fcn', [sys '/lag'], ...
    'Numerator', 'act.pole', 'Denominator', '[1 act.pole]');
add_block('simulink/Ports & Subsystems/Out1', [sys '/u_act']);
connect(sys, {'u_cmd/1', 'limit/1'; 'limit/1', 'lag/1'; 'lag/1', 'u_act/1'});
end

function make_disturbance(sys)
add_block('simulink/Sources/From Workspace', [sys '/push_schedule'], 'VariableName', 'dist_signal', ...
    'Interpolate', 'off', 'OutputAfterFinalValue', 'Holding final value');
add_block('simulink/Ports & Subsystems/Out1', [sys '/Fd']);
connect(sys, {'push_schedule/1', 'Fd/1'});
end

function make_reference(sys)
add_block('simulink/Sources/Step', [sys '/step'], 'Time', 'ref_step.step_time', ...
    'Before', '0', 'After', 'ref_step.amplitude');
add_block('simulink/Ports & Subsystems/Out1', [sys '/pos_ref']);
connect(sys, {'step/1', 'pos_ref/1'});
end

function make_open_loop(sys)
% The uncontrolled system: the reference step is applied directly as the force
% command, which gives the open-loop unit step response.
add_block('simulink/Ports & Subsystems/In1', [sys '/state']);
add_block('simulink/Ports & Subsystems/In1', [sys '/pos_ref']);
add_block('simulink/Sinks/Terminator', [sys '/unused_state']);
add_block('simulink/Sources/Constant', [sys '/no_ref'], 'Value', '0');
add_block('simulink/Ports & Subsystems/Out1', [sys '/u_cmd']);
add_block('simulink/Ports & Subsystems/Out1', [sys '/ref']);
connect(sys, {'state/1', 'unused_state/1'; 'pos_ref/1', 'u_cmd/1'; 'no_ref/1', 'ref/1'});
end

function make_monitor(sys)
add_block('simulink/Ports & Subsystems/In1', [sys '/state']);
selector = {'IndexOptions', 'Index vector (dialog)', 'InputPortWidth', '4'};
add_block('simulink/Signal Routing/Selector', [sys '/pos'], selector{:}, 'Indices', '1');
add_block('simulink/Signal Routing/Selector', [sys '/angle'], selector{:}, 'Indices', '3');
add_block('simulink/Math Operations/Abs', [sys '/abs_pos']);
add_block('simulink/Math Operations/Abs', [sys '/abs_angle']);
add_block('simulink/Sources/Constant', [sys '/track_limit'], 'Value', 'mon.track_limit');
add_block('simulink/Sources/Constant', [sys '/angle_limit'], 'Value', 'mon.angle_limit');
add_block('simulink/Logic and Bit Operations/Relational Operator', [sys '/off_track'], 'Operator', '>');
add_block('simulink/Logic and Bit Operations/Relational Operator', [sys '/fallen_over'], 'Operator', '>');
add_block('simulink/Logic and Bit Operations/Logical Operator', [sys '/stop_condition'], 'Operator', 'OR');
add_block('simulink/Sinks/Stop Simulation', [sys '/stop']);
add_block('simulink/Ports & Subsystems/Out1', [sys '/fallen']);
connect(sys, {
    'state/1', 'pos/1'
    'state/1', 'angle/1'
    'pos/1', 'abs_pos/1'
    'angle/1', 'abs_angle/1'
    'abs_pos/1', 'off_track/1'
    'track_limit/1', 'off_track/2'
    'abs_angle/1', 'fallen_over/1'
    'angle_limit/1', 'fallen_over/2'
    'off_track/1', 'stop_condition/1'
    'fallen_over/1', 'stop_condition/2'
    'stop_condition/1', 'stop/1'
    'stop_condition/1', 'fallen/1'
    });
end

function make_harness(sys)
add_variant(sys, 'plant', {'u_act', 'Fd'}, {'state'}, {'linear_plant', 'PLANT == 1'});
add_variant(sys, 'controller', {'state', 'pos_ref'}, {'u_cmd', 'ref'}, {
    'fuzzy_angle', 'CONTROLLER == 1'
    'open_loop', 'CONTROLLER == 2'
    'fuzzy_cascade', 'CONTROLLER == 3'
    'pid_cascade', 'CONTROLLER == 4'
    'lut_cascade', 'CONTROLLER == 5'
    });
for name = {'actuator', 'disturbance', 'reference', 'monitor'}
    add_block('simulink/Ports & Subsystems/Subsystem Reference', [sys '/' name{1}], ...
        'ReferencedSubsystem', name{1});
end
connect(sys, {
    'controller/1', 'actuator/1'
    'actuator/1', 'plant/1'
    'disturbance/1', 'plant/2'
    'plant/1', 'controller/1'
    'reference/1', 'controller/2'
    'plant/1', 'monitor/1'
    });
logs = {
    'state_log', 'plant/1'
    'pos_ref_log', 'reference/1'
    'ref_log', 'controller/2'
    'u_cmd_log', 'controller/1'
    'u_act_log', 'actuator/1'
    'fd_log', 'disturbance/1'
    'fallen_log', 'monitor/1'
    };
for k = 1:size(logs, 1)
    % Sample time 0 logs every solver step; inherited, a constant source such
    % as the reference of fuzzy_angle would be logged only once.
    add_block('simulink/Sinks/To Workspace', [sys '/' logs{k, 1}], ...
        'VariableName', logs{k, 1}, 'SaveFormat', 'Array', 'SampleTime', '0');
    connect(sys, {logs{k, 2}, [logs{k, 1} '/1']});
end
add_scopes(sys);
set_param(sys, 'Solver', 'ode45', 'MaxStep', '1e-3', 'RelTol', '1e-6', 'StopTime', '20', ...
    'ZeroCrossControl', 'DisableAll', 'EnablePacing', 'on', 'PacingRate', '1', ...
    'InitFcn', 'load_model_defaults;');
end

function add_scopes(sys)
% Live view only; report figures are drawn from the To Workspace logs.
selector = {'IndexOptions', 'Index vector (dialog)', 'InputPortWidth', '4'};
add_block('simulink/Signal Routing/Selector', [sys '/pos_select'], selector{:}, 'Indices', '1');
add_block('simulink/Signal Routing/Selector', [sys '/angle_select'], selector{:}, 'Indices', '3');
for name = {'position_signals', 'angle_signals', 'force_signals'}
    add_block('simulink/Signal Routing/Mux', [sys '/' name{1}], 'Inputs', '2');
end
for name = {'position', 'angle', 'force', 'push'}
    add_block('simulink/Sinks/Scope', [sys '/' name{1}]);
end
connect(sys, {
    'plant/1', 'pos_select/1'
    'plant/1', 'angle_select/1'
    'reference/1', 'position_signals/1'
    'pos_select/1', 'position_signals/2'
    'controller/2', 'angle_signals/1'
    'angle_select/1', 'angle_signals/2'
    'controller/1', 'force_signals/1'
    'actuator/1', 'force_signals/2'
    'position_signals/1', 'position/1'
    'angle_signals/1', 'angle/1'
    'force_signals/1', 'force/1'
    'disturbance/1', 'push/1'
    });
end

function add_variant(sys, name, ins, outs, choices)
blk = [sys '/' name];
add_block('simulink/Ports & Subsystems/Variant Subsystem', blk);
delete_line(find_system(blk, 'SearchDepth', 1, 'MatchFilter', @Simulink.match.allVariants, ...
    'FindAll', 'on', 'Type', 'line'));
defaults = setdiff(find_system(blk, 'SearchDepth', 1, 'MatchFilter', @Simulink.match.allVariants, ...
    'Type', 'block'), {blk});
for k = 1:numel(defaults)
    delete_block(defaults{k});
end
% Variant choices connect to the container ports by name, so these names
% must match the port names inside the module files.
for k = 1:numel(ins)
    add_block('simulink/Ports & Subsystems/In1', [blk '/' ins{k}]);
end
for k = 1:numel(outs)
    add_block('simulink/Ports & Subsystems/Out1', [blk '/' outs{k}]);
end
for k = 1:size(choices, 1)
    choice = [blk '/' choices{k, 1}];
    add_block('simulink/Ports & Subsystems/Subsystem Reference', choice, 'ReferencedSubsystem', choices{k, 1});
    set_param(choice, 'VariantControl', choices{k, 2});
end
end

function connect(sys, pairs)
for k = 1:size(pairs, 1)
    add_line(sys, pairs{k, 1}, pairs{k, 2}, 'autorouting', 'smart');
end
end
