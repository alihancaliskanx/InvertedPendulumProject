function [live, out] = live_step(live, push_force, dt)
% Advances the live preview by dt seconds with a tip push of push_force N held
% during the step, on top of the scheduled pushes. Plant, actuator lag and PID
% integrators are integrated together with RK4 in steps of at most live.h, and
% the controller is evaluated at every stage, as the continuous model is.
% Like the monitor block, a fall or a run off the track stops the motion.
n = ceil(dt/live.h - 1e-9);
h = dt/n;
x = [live.state; live.u_act; live.integral];
t0 = live.t;
for k = 1:n
    if live.fallen
        break
    end
    t = t0 + (k - 1)*h;
    k1 = rates(live, t, x, push_force);
    k2 = rates(live, t + h/2, x + h/2*k1, push_force);
    k3 = rates(live, t + h/2, x + h/2*k2, push_force);
    k4 = rates(live, t + h, x + h*k3, push_force);
    x = x + h/6*(k1 + 2*k2 + 2*k3 + k4);
    live.t = t0 + k*h;
    live.fallen = abs(x(3)) > live.mon.angle_limit || abs(x(1)) > live.mon.track_limit;
end
live.state = x(1:4);
live.u_act = x(5);
live.integral = x(6:7);

[~, c] = rates(live, live.t, x, push_force);
out = struct('t', live.t, 'state', live.state, 'u_cmd', c.u_cmd, 'u_act', live.u_act, 'ref', c.ref, ...
    'pos_ref', c.pos_ref, 'Fd', c.Fd, 'fallen', live.fallen, 'inner_in', c.inner_in, 'outer_in', c.outer_in);
end

function [dx, c] = rates(live, t, x, push_force)
c.pos_ref = live.ref_step.amplitude*(t >= live.ref_step.step_time);
e_x = c.pos_ref - x(1);
de_x = -x(2);
o = live.ctrl_outer;
c.outer_in = min(max([o.g0*e_x, o.g1*de_x], live.outer_range(:, 1)'), live.outer_range(:, 2)');
switch live.controller
    case "open_loop"
        c.ref = 0;
    case "pid_cascade"
        g = live.pid.outer;
        c.ref = g.kp*e_x + g.ki*x(6) + g.kd*de_x;
    case "fuzzy_cascade"
        c.ref = o.h*live.fuzzy{1}(c.outer_in);
    case "lut_cascade"
        c.ref = o.h*live.lut{1}(c.outer_in);
end
if live.controller ~= "open_loop"
    c.ref = min(max(c.ref, -o.ref_limit), o.ref_limit);
end
e = c.ref - x(3);
de = -x(4);
i = live.ctrl;
c.inner_in = min(max([i.g0*e, i.g1*de], live.inner_range(:, 1)'), live.inner_range(:, 2)');
switch live.controller
    case "open_loop"
        % The reference step goes straight to the force command.
        c.u_cmd = c.pos_ref;
    case "pid_cascade"
        g = live.pid.inner;
        c.u_cmd = -(g.kp*e + g.ki*x(7) + g.kd*de);
    case "fuzzy_cascade"
        c.u_cmd = i.h*live.fuzzy{2}(c.inner_in);
    case "lut_cascade"
        c.u_cmd = i.h*live.lut{2}(c.inner_in);
end
% From Workspace with interpolation off holds the last row at or before t.
sig = live.dist_signal;
c.Fd = push_force + sig(find(sig(:, 1) <= t, 1, 'last'), 2);
u = min(max(c.u_cmd, -live.act.limit), live.act.limit);
dx = [linear_pendulum_dynamics(x(1:4), x(5), c.Fd, live.plant_prm)
    live.act.pole*(u - x(5))
    e_x
    e];
end
