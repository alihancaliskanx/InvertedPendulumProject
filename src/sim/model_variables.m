function vars = model_variables(cfg)
% Maps a configuration to the workspace variables pendulum_sim reads. Field
% names of the result are the variable names.
plants = ["linear" "multibody"];
controllers = ["fuzzy_angle" "open_loop" "fuzzy_cascade" "pid_cascade" "lut_cascade"];
plant_id = find(plants == cfg.plant.name);
controller_id = find(controllers == cfg.controller.name);
if isempty(plant_id) || isempty(controller_id)
    error('pendulum:unknownVariant', 'Unknown plant "%s" or controller "%s".', ...
        cfg.plant.name, cfg.controller.name);
end
% A misspelled field would otherwise be ignored and the run would silently
% use the default value.
extra = unknown_fields(cfg, sim_config(cfg.plant.name), "");
if ~isempty(extra)
    error('pendulum:unknownField', 'Unknown configuration field(s): %s.', strjoin(extra, ', '));
end

vars.PLANT = plant_id;
vars.CONTROLLER = controller_id;
vars.plant_prm = cfg.plant.prm;
vars.x0 = cfg.plant.x0;
vars.ctrl = struct('g0', cfg.controller.g0, 'g1', cfg.controller.g1, 'h', cfg.controller.h);
vars.ctrl_outer = cfg.controller.outer;
vars.fis_inner = load_fis(cfg.controller.fis_inner);
vars.fis_outer = load_fis(cfg.controller.fis_outer);
vars.pid = cfg.controller.pid;
vars.lut_inner = build_fis_table(vars.fis_inner, cfg.controller.lut_points);
vars.lut_outer = build_fis_table(vars.fis_outer, cfg.controller.lut_points);
vars.act = cfg.actuator;
vars.dist_signal = push_signal(cfg.disturbance.pushes, cfg.sim.t_stop);
vars.ref_step = cfg.reference;
vars.mon = cfg.monitor;
end

function extra = unknown_fields(cfg, ref, prefix)
extra = strings(0, 1);
names = fieldnames(cfg);
for k = 1:numel(names)
    name = prefix + names{k};
    if ~isfield(ref, names{k})
        extra(end+1) = name; %#ok<AGROW>
    elseif isstruct(cfg.(names{k})) && isstruct(ref.(names{k}))
        extra = [extra; unknown_fields(cfg.(names{k}), ref.(names{k}), name + ".")]; %#ok<AGROW>
    end
end
end

function sig = push_signal(pushes, t_stop)
% Piecewise-constant [time value] table for a From Workspace block with
% interpolation off.
pushes = sortrows(pushes, 1);
sig = [0 0];
for k = 1:size(pushes, 1)
    sig = [sig; pushes(k, 1) pushes(k, 2); pushes(k, 1) + pushes(k, 3) 0]; %#ok<AGROW>
end
sig = [sig; max(t_stop, sig(end, 1)) 0];
end
