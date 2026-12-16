function pid = pid_start_gains(prm, act_pole, wc)
% Starting gains for pid_cascade: pidtune on the linearized model, the inner
% loop at crossover wc(1) first, then the outer loop at wc(2) around it.
[A, B] = linear_pendulum_linearization(prm);
plant = tf(act_pole, [1 act_pole])*ss(A, B, [0 0 1 0], 0);
% u_cmd = -C(s)*e, so the inner loop sees the plant with the opposite sign.
pid.inner = gains(pidtune(-plant, 'PID', wc(1)));
pid.outer = struct('kp', 0, 'ki', 0, 'kd', 0);
[~, outer_plant] = pid_cascade_linear(prm, act_pole, pid);
pid.outer = gains(pidtune(outer_plant, 'PID', wc(2)));
end

function g = gains(c)
g = struct('kp', c.Kp, 'ki', c.Ki, 'kd', c.Kd);
end
