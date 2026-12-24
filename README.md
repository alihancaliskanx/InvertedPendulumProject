# Inverted Pendulum Fuzzy Control

Simulink model of a linear inverted pendulum (cart-pole). The default experiment moves the cart 1 m while a cascade fuzzy controller keeps the rod upright: an outer fuzzy loop turns the cart position error into a rod angle reference, and the inner loop is the Lecture 9 fuzzy PD controller (Passino and Yurkovich, Fuzzy Control, Chapter 2).

## Requirements

- MATLAB R2026b with Simulink, Fuzzy Logic Toolbox, Symbolic Math Toolbox, Control System Toolbox, Simscape and Simscape Multibody
- A C compiler supported by Simulink (the plant's MATLAB Function block and the Fuzzy Logic Controller blocks are compiled for simulation)

## Running the model

From the repository folder in MATLAB:

```matlab
open_pendulum_sim
```

To use the interactive App Designer app instead:

```matlab
pendulum_app
```

`pendulum_app.mlapp` opens in App Designer (`appdesigner('pendulum_app.mlapp')`). It runs the cascades live in a 3D view of the Simscape cart-pole, with single pushes, light and dark themes, editable PID, FLC and LUT gains and a stability readout; it also compares the three cascades in the format of the report, shows the membership functions, rule table and control surface of both fuzzy controllers with the current operating point, and shows the LUT, robustness and model results. Its source in App Designer's code layout is `app/pendulum_app.m`; after editing that file, rebuild the app with `build_app`.

Press Run. When MATLAB has a Java runtime, `open_pendulum_sim` sets `PLANT = 2`, the Simscape Multibody cart-pole, so the Multibody Explorer opens and shows the run in 3D; otherwise it sets `PLANT = 1`, the equation-based plant. Both plants give the same trajectories, and `PLANT` can be changed after `open_pendulum_sim`. Missing parameters are filled in from `sim_config("linear")`; variables already in the base workspace are kept, so they can be changed before pressing Run. The first run in a MATLAB session compiles the model and takes one to two minutes before the simulation starts. Double-click the Scopes `position`, `angle`, `force` and `push` to watch the signals in real time.

While the model runs, the buttons `<< Push left` and `Push right >>` on the canvas push the rod tip for as long as they are held. The slider under them (`push_gain`, 0 to 10) sets the push in N and can be moved during the run. Every press pushes for at least 0.2 s, so a quick click has a visible effect too; a longer press ends when the button is released. At the default 1 N a push of 0.1-0.3 s is recovered. `open_pendulum_sim` sets Stop Time to `inf` and widens the track limit to 100 m, so a run from the editor goes on until Stop is pressed or the rod falls, and the cart can leave the 10 m track drawn in the Multibody Explorer. Such a run logs about 0.3 GB per hour. The saved model keeps the 20 s of the step experiment, and scripted runs keep their own stop time and the 5 m limit. The buttons and the slider change block parameters, so close the model without saving it afterwards.

The 3D view uses Simscape Multibody rather than Simulink 3D Animation. In R2026b the VR Sink blocks no longer run, and the Unreal Engine blocks are supported on Linux only for Debian-based systems.

R2026b installs without a Java runtime, and the Multibody Explorer needs one. Install a Java runtime (tested with Java 11), point MATLAB at it once and restart MATLAB, for example:

```matlab
jenv("/usr/lib/jvm/java-11-openjdk")
```

From a script:

```matlab
add_project_paths
cfg = sim_config("linear");
cfg.reference.amplitude = 0.5;
res = run_simulation(cfg);
plot(res.t, res.pos, res.t, res.pos_ref)
```

`sim_config("multibody")` selects the Simscape Multibody plant; scripted runs keep the Mechanics Explorer closed. `cfg.controller.name` selects the controller: `fuzzy_cascade` (default), `pid_cascade` (PID in both loops), `lut_cascade` (both fuzzy controllers replaced by 2-D lookup tables sampled from them), `fuzzy_angle` (Lecture 9 angle loop only) or `open_loop` (the uncontrolled system: the step is applied as a force).

## Build and tests

```
matlab -batch "addpath(pwd); add_project_paths; build_artifacts"
```

```
matlab -batch "addpath(pwd); add_project_paths; build_artifacts; suite = runtests('tests'); disp(suite.table); assertSuccess(suite)"
```

`build_artifacts` regenerates the plant equations and creates FIS and model files only when they are missing.

## Results

```
matlab -batch "addpath(pwd); add_project_paths; export_results"
```

`export_results` writes the comparison of the uncontrolled system and the PID, FLC and LUT cascades on the 1 m step (`results/comparison/`: CSV and LaTeX table rows, step response, angle and force, open-loop fall), the membership functions, control surfaces and rule tables of both FIS (`results/fis/`), the LUT grid resolution study (`results/lut/`) and the parameter-variation and tip-push robustness study (`results/robustness/`). `tune_pid_cascade` reruns the PID gain search into `results/tuning/`.
