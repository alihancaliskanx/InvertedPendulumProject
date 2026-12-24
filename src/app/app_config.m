function cfg = app_config(p)
% Configuration for run_simulation from the app's flat parameter set. In
% pendulum_sim the FLC and LUT cascades read the same scaling gains (ctrl and
% ctrl_outer), so the lut_* gains fill them only for the LUT cascade. The PID
% cascade shares ref_limit with the FLC.
cfg = sim_config(p.plant);
cfg.plant.prm(1:3) = [p.M; p.m; p.l];
cfg.plant.x0(3) = deg2rad(p.theta0);
cfg.controller.name = string(p.controller);
if cfg.controller.name == "lut_cascade"
    law = "lut_";
    limit = p.lut_ref_limit;
else
    law = "flc_";
    limit = p.ref_limit;
end
cfg.controller.g0 = p.(law + "inner_g0");
cfg.controller.g1 = p.(law + "inner_g1");
cfg.controller.h = p.(law + "inner_h");
cfg.controller.outer = struct('g0', p.(law + "outer_g0"), 'g1', p.(law + "outer_g1"), ...
    'h', p.(law + "outer_h"), 'ref_limit', limit);
cfg.controller.pid.inner = struct('kp', p.pid_inner_kp, 'ki', p.pid_inner_ki, 'kd', p.pid_inner_kd);
cfg.controller.pid.outer = struct('kp', p.pid_outer_kp, 'ki', p.pid_outer_ki, 'kd', p.pid_outer_kd);
cfg.controller.lut_points = p.lut_points;
cfg.reference = struct('step_time', p.step_time, 'amplitude', p.step_amplitude);
cfg.sim.t_stop = p.t_stop;
if p.push_magnitude ~= 0
    cfg.disturbance.pushes = [p.push_time p.push_magnitude p.push_duration];
end
end
