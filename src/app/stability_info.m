function info = stability_info(p)
% Small-signal stability of the selected loop around upright at rest. Near the
% origin the fuzzy and lookup-table laws act like PD laws whose gains are the
% slopes of their surfaces there, so every cascade uses pid_cascade_linear.
cfg = app_config(p);
c = cfg.controller;
if c.name == "open_loop"
    A = linear_pendulum_linearization(cfg.plant.prm);
    poles = [eig(A); -cfg.actuator.pole];
else
    if c.name == "pid_cascade"
        pid = c.pid;
    else
        so = origin_slopes(load_fis(c.fis_outer), c);
        si = origin_slopes(load_fis(c.fis_inner), c);
        % ref = h*F(g0*e_x, g1*de_x) and u_cmd = h*F(g0*e, g1*de), while the
        % PID inner law is u_cmd = -(kp*e + kd*de).
        pid.outer = struct('kp', c.outer.h*c.outer.g0*so(1), 'ki', 0, 'kd', c.outer.h*c.outer.g1*so(2));
        pid.inner = struct('kp', -c.h*c.g0*si(1), 'ki', 0, 'kd', -c.h*c.g1*si(2));
    end
    sys = pid_cascade_linear(cfg.plant.prm, cfg.actuator.pole, pid);
    % States: pos, pos_dot, angle, angle_dot, u_act, inner and outer integral.
    % An integral with zero gain feeds nothing back, so its column of the
    % closed-loop matrix is zero and it only adds an exact pole at 0.
    keep = [true(5, 1); pid.inner.ki ~= 0; pid.outer.ki ~= 0];
    poles = eig(sys.A(keep, keep));
end
info.stable = max(real(poles)) < 0;
info.dominant_pole = max(real(poles));
info.poles = poles;
if info.stable
    word = "Kararlı";
else
    word = "Kararsız";
end
info.text = sprintf("%s (kutup %+.2f)", word, info.dominant_pole);
end

function s = origin_slopes(fis, c)
% Central differences at the origin. The step is far inside the first grid
% cell, so for the LUT this is the slope of the table the loop actually sees.
d = 1e-4;
if c.name == "lut_cascade"
    t = build_fis_table(fis, c.lut_points);
    F = griddedInterpolant({t.bp1, t.bp2}, t.table);
else
    F = @(x) evalfis(fis, x);
end
s = [F([d 0]) - F([-d 0]), F([0 d]) - F([0 -d])]/(2*d);
end
