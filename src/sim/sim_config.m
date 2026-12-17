function cfg = sim_config(plant)
arguments
    plant (1,1) string {mustBeMember(plant, ["linear" "multibody"])}
end
p = linear_pendulum_params();
cfg.plant = struct('name', plant, 'prm', [p.M; p.m; p.l; p.g], 'x0', zeros(4, 1));
cfg.controller = struct('name', "fuzzy_cascade", 'fis_inner', "linear_angle.fis", ...
    'g0', 2, 'g1', 0.1, 'h', 3, 'fis_outer', "linear_position.fis", ...
    'outer', struct('g0', 0.15, 'g1', 0.4, 'h', 0.15, 'ref_limit', 0.3), ...
    'pid', struct('inner', struct('kp', 67.9, 'ki', 96.5, 'kd', 11.9), ...
    'outer', struct('kp', 0.07, 'ki', 0, 'kd', 0.13)), 'lut_points', 65);
% Cart position step in m.
cfg.reference = struct('step_time', 1, 'amplitude', 1);
cfg.actuator = struct('limit', 20, 'pole', 100);
% One row per push: [start_time magnitude duration], magnitude in N at the rod tip.
cfg.disturbance = struct('pushes', zeros(0, 3));
cfg.monitor = struct('angle_limit', pi/2, 'track_limit', 5);
cfg.sim = struct('t_stop', 20, 'max_step', 1e-3);
end
