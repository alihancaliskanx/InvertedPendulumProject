function res = run_simulation(cfg)
vars = model_variables(cfg);
in = Simulink.SimulationInput('pendulum_sim');
names = fieldnames(vars);
for k = 1:numel(names)
    in = in.setVariable(names{k}, vars.(names{k}));
end
% The InitFcn fills the base workspace for runs from the editor; scripted runs
% get every variable from the SimulationInput and must not leave defaults behind.
in = in.setModelParameter('StopTime', num2str(cfg.sim.t_stop), 'MaxStep', num2str(cfg.sim.max_step), ...
    'EnablePacing', 'off', 'InitFcn', '', 'SimMechanicsOpenEditorOnUpdate', 'off');
out = sim(in);

% The state is a 4x1 column signal, which To Workspace logs as 4x1xN.
s = permute(out.state_log, [3 1 2]);
res.t = out.tout;
res.pos = s(:, 1);
res.pos_dot = s(:, 2);
res.angle = s(:, 3);
res.angle_dot = s(:, 4);
% Controllers built from gains and lookup tables give 1x1 matrix signals, which
% To Workspace also logs as 1x1xN.
res.pos_ref = out.pos_ref_log(:);
res.ref = out.ref_log(:);
res.u_cmd = out.u_cmd_log(:);
res.u_act = out.u_act_log(:);
res.Fd = out.fd_log(:);
res.fallen = any(out.fallen_log);
end
