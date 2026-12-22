function open_pendulum_sim()
add_project_paths();
% The Multibody Explorer shows runs of the Simscape Multibody plant in 3D but
% needs Java, which R2026b does not install. Without Java, editor runs of that
% plant can stall at time 0, so the equation-based plant is used instead.
assignin('base', 'PLANT', 1 + usejava('jvm'));
% A strong push from the buttons can carry the cart past the 5 m track limit
% of the experiments. Interactive runs allow 100 m and go on until Stop is
% pressed or the rod falls; scripted runs keep 5 m and their own stop time.
mon = sim_config("linear").monitor;
mon.track_limit = 100;
assignin('base', 'mon', mon);
open_system('pendulum_sim');
set_param('pendulum_sim', 'StopTime', 'inf', 'MaxStep', '5e-3');
% Leave the saved file at the 20 s / 1e-3 s of the step experiment; without this,
% closing the model asks to save the interactive settings.
set_param('pendulum_sim', 'Dirty', 'off');
end
