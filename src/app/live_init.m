function live = live_init(p)
% Pure MATLAB copy of pendulum_sim for the app's real-time preview, advanced
% by live_step. It holds the same model variables a Simulink run gets, so the
% FIS objects, lookup tables and push schedule are the ones the model uses.
live = model_variables(app_config(p));
live.controller = string(p.controller);
% RK4 evaluates the controller at every stage, two FIS evaluations for the
% fuzzy cascade. At 5 ms steps that cascade needs about 1 ms for a 40 ms frame
% (4.4 ms at 1 ms steps) and stays within 3e-4 m of the Simulink run.
if live.controller == "fuzzy_cascade"
    live.h = 5e-3;
else
    live.h = 1e-3;
end
% Input ranges as [min max] rows; out-of-range inputs are clipped like the
% Fuzzy Logic Controller block and the 2-D Lookup Table with Clip do.
live.inner_range = vertcat(live.fis_inner.Inputs.Range);
live.outer_range = vertcat(live.fis_outer.Inputs.Range);
live.lut = {griddedInterpolant({live.lut_outer.bp1, live.lut_outer.bp2}, live.lut_outer.table), ...
    griddedInterpolant({live.lut_inner.bp1, live.lut_inner.bp2}, live.lut_inner.table)};
live.fuzzy = {fis_evaluator(live.fis_outer), fis_evaluator(live.fis_inner)};
live.t = 0;
live.state = live.x0;
live.u_act = 0;
% Outer and inner PID integrators.
live.integral = [0; 0];
live.fallen = false;
end
