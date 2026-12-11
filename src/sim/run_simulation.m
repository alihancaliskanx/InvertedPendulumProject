function res = run_simulation(cfg)
plants = "linear";
controllers = "fuzzy_angle";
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

in = Simulink.SimulationInput('pendulum_sim');
in = in.setVariable('PLANT', plant_id);
in = in.setVariable('CONTROLLER', controller_id);
in = in.setVariable('plant_prm', cfg.plant.prm);
in = in.setVariable('x0', cfg.plant.x0);
in = in.setVariable('ctrl', struct('g0', cfg.controller.g0, 'g1', cfg.controller.g1, 'h', cfg.controller.h));
in = in.setVariable('fis_inner', readfis(cfg.controller.fis_inner));
in = in.setVariable('act', cfg.actuator);
in = in.setVariable('dist_signal', push_signal(cfg.disturbance.pushes, cfg.sim.t_stop));
in = in.setModelParameter('StopTime', num2str(cfg.sim.t_stop), 'MaxStep', num2str(cfg.sim.max_step));
out = sim(in);

% The state is a 4x1 column signal, which To Workspace logs as 4x1xN.
s = permute(out.state_log, [3 1 2]);
res.t = out.tout;
res.pos = s(:, 1);
res.pos_dot = s(:, 2);
res.angle = s(:, 3);
res.angle_dot = s(:, 4);
res.ref = out.ref_log;
res.u_cmd = out.u_cmd_log;
res.u_act = out.u_act_log;
res.Fd = out.fd_log;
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
