function [sys, outer_plant] = pid_cascade_linear(prm, act_pole, pid)
% Linearized PID cascade with the derivative on the measured rates and no
% saturation. sys maps pos_ref to [pos; angle; u_cmd] with both loops closed;
% outer_plant maps the angle reference to pos with only the inner loop closed.
[A, B] = linear_pendulum_linearization(prm);
a = pid.inner;
o = pid.outer;
% Inner-loop states: pos, pos_dot, angle, angle_dot, u_act and the integral of
% the angle error. u_cmd = cu*x + du*ref.
I = eye(6);
cu = a.kp*I(3, :) + a.kd*I(4, :) - a.ki*I(6, :);
du = -a.kp;
Ai = [A, B, zeros(4, 1); act_pole*(cu - I(5, :)); -I(3, :)];
Bi = [zeros(4, 1); act_pole*du; 1];
outer_plant = ss(Ai, Bi, I(1, :), 0);

% Outer loop: ref = kx*x + o.ki*z + o.kp*pos_ref, z being the integral of the
% position error.
kx = -o.kp*I(1, :) - o.kd*I(2, :);
Acl = [Ai + Bi*kx, o.ki*Bi; -I(1, :), 0];
Bcl = [o.kp*Bi; 1];
Ccl = [I(1, :), 0; I(3, :), 0; cu + du*kx, du*o.ki];
Dcl = [0; 0; du*o.kp];
sys = ss(Acl, Bcl, Ccl, Dcl);
end
