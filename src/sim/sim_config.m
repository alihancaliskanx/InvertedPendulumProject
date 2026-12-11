function cfg = sim_config(plant)
arguments
    plant (1,1) string {mustBeMember(plant, "linear")}
end
p = linear_pendulum_params();
cfg.plant = struct('name', plant, 'prm', [p.M; p.m; p.l; p.g], 'x0', [0; 0; 0.1; 0]);
cfg.controller = struct('name', "fuzzy_angle", 'fis_inner', "linear_angle.fis", ...
    'g0', 1, 'g1', 0.1, 'h', 1);
cfg.actuator = struct('limit', 20, 'pole', 100);
% One row per push: [start_time magnitude duration], magnitude in N at the rod tip.
cfg.disturbance = struct('pushes', zeros(0, 3));
cfg.sim = struct('t_stop', 3, 'max_step', 1e-3);
end
