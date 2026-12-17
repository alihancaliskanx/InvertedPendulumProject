function open_pendulum_sim()
add_project_paths();
% The Multibody Explorer shows runs of the Simscape Multibody plant in 3D but
% needs Java, which R2026b does not install. Without Java, editor runs of that
% plant can stall at time 0, so the equation-based plant is used instead.
assignin('base', 'PLANT', 1 + usejava('jvm'));
open_system('pendulum_sim');
end
