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
fis_file = fullfile(fis_dir, 'linear_angle.fis');
if ~isfile(fis_file)
    writeFIS(build_lecture9_fis(), fis_file);
    created(end+1) = fis_file;
end

modules = {
    'linear_plant', @make_linear_plant
    'fuzzy_angle', @make_fuzzy_angle
    'actuator', @make_actuator
    'disturbance', @make_disturbance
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
add_block(flc{1}, [sys '/fuzzy_controller'], 'FIS', 'fis_inner', 'OutOfRangeInputValueMessage', 'none');
add_block('simulink/Math Operations/Gain', [sys '/h'], 'Gain', 'ctrl.h');
add_block('simulink/Ports & Subsystems/Out1', [sys '/u_cmd']);
add_block('simulink/Ports & Subsystems/Out1', [sys '/ref']);
connect(sys, {
    'state/1', 'angle/1'
    'state/1', 'angle_dot/1'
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

function make_harness(sys)
add_variant(sys, 'plant', {'u_act', 'Fd'}, {'state'}, 'linear_plant', 'PLANT == 1');
add_variant(sys, 'controller', {'state'}, {'u_cmd', 'ref'}, 'fuzzy_angle', 'CONTROLLER == 1');
add_block('simulink/Ports & Subsystems/Subsystem Reference', [sys '/actuator'], 'ReferencedSubsystem', 'actuator');
add_block('simulink/Ports & Subsystems/Subsystem Reference', [sys '/disturbance'], 'ReferencedSubsystem', 'disturbance');
connect(sys, {
    'controller/1', 'actuator/1'
    'actuator/1', 'plant/1'
    'disturbance/1', 'plant/2'
    'plant/1', 'controller/1'
    });
logs = {
    'state_log', 'plant/1'
    'ref_log', 'controller/2'
    'u_cmd_log', 'controller/1'
    'u_act_log', 'actuator/1'
    'fd_log', 'disturbance/1'
    };
for k = 1:size(logs, 1)
    add_block('simulink/Sinks/To Workspace', [sys '/' logs{k, 1}], ...
        'VariableName', logs{k, 1}, 'SaveFormat', 'Array');
    connect(sys, {logs{k, 2}, [logs{k, 1} '/1']});
end
set_param(sys, 'Solver', 'ode45', 'MaxStep', '1e-3', 'RelTol', '1e-6', 'StopTime', '3');
end

function add_variant(sys, name, ins, outs, choice, condition)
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
add_block('simulink/Ports & Subsystems/Subsystem Reference', [blk '/' choice], 'ReferencedSubsystem', choice);
set_param([blk '/' choice], 'VariantControl', condition);
end

function connect(sys, pairs)
for k = 1:size(pairs, 1)
    add_line(sys, pairs{k, 1}, pairs{k, 2}, 'autorouting', 'smart');
end
end
