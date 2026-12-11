function derive_linear_pendulum()
syms pos theta pos_dot theta_dot pos_ddot theta_ddot F Fd M m l g real
q = [pos; theta];
qd = [pos_dot; theta_dot];
qdd = [pos_ddot; theta_ddot];
state = [pos; pos_dot; theta; theta_dot];
prm = [M; m; l; g];

com = [pos + l*sin(theta); l*cos(theta)];
com_vel = jacobian(com, q) * qd;
T = M*pos_dot^2/2 + m*(com_vel.' * com_vel)/2 + (m*(2*l)^2/12)*theta_dot^2/2;
V = m*g*l*cos(theta);
L = T - V;

tip = [pos + 2*l*sin(theta); 2*l*cos(theta)];
Q = [F; 0] + jacobian(tip, q).' * [Fd; 0];

dL_dqd = jacobian(L, qd).';
eom = jacobian(dL_dqd, q)*qd + jacobian(dL_dqd, qd)*qdd - jacobian(L, q).' - Q;
mass = jacobian(eom, qdd);
acc = simplify(-mass \ subs(eom, qdd, [0; 0]));

dstate = [pos_dot; acc(1); theta_dot; acc(2)];
E = simplify(T + V);
upright = [state; F; Fd];
A = simplify(subs(jacobian(dstate, state), upright, zeros(6, 1)));
B = simplify(subs(jacobian(dstate, F), upright, zeros(6, 1)));

out = fullfile(fileparts(mfilename('fullpath')), 'generated');
if ~isfolder(out)
    mkdir(out);
end
matlabFunction(dstate, 'File', fullfile(out, 'linear_pendulum_dynamics'), ...
    'Vars', {state, F, Fd, prm}, 'Outputs', {'dstate'});
matlabFunction(E, 'File', fullfile(out, 'linear_pendulum_energy'), ...
    'Vars', {state, prm}, 'Outputs', {'E'});
matlabFunction(A, B, 'File', fullfile(out, 'linear_pendulum_linearization'), ...
    'Vars', {prm}, 'Outputs', {'A', 'B'});
end
