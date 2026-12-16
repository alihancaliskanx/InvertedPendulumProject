# Inverted Pendulum Fuzzy Control

Simulink model of a linear inverted pendulum (cart-pole). The default experiment moves the cart 1 m while a cascade fuzzy controller keeps the rod upright: an outer fuzzy loop turns the cart position error into a rod angle reference, and the inner loop is the Lecture 9 fuzzy PD controller (Passino and Yurkovich, Fuzzy Control, Chapter 2).

## Requirements

- MATLAB R2026b with Simulink, Fuzzy Logic Toolbox, Symbolic Math Toolbox and Control System Toolbox
- A C compiler supported by Simulink (the plant's MATLAB Function block and the Fuzzy Logic Controller blocks are compiled for simulation)

## Running the model

From the repository folder in MATLAB:

```matlab
open_pendulum_sim
```

Press Run. Missing parameters are filled in from `sim_config("linear")`; variables already in the base workspace are kept, so they can be changed before pressing Run. The first run in a MATLAB session compiles the model and takes one to two minutes before the simulation starts. Double-click the Scopes `position`, `angle`, `force` and `push` to watch the run in real time.

From a script:

```matlab
add_project_paths
cfg = sim_config("linear");
cfg.reference.amplitude = 0.5;
res = run_simulation(cfg);
plot(res.t, res.pos, res.t, res.pos_ref)
```

`cfg.controller.name` selects the controller: `fuzzy_cascade` (default), `pid_cascade` (PID in both loops), `lut_cascade` (both fuzzy controllers replaced by 2-D lookup tables sampled from them), `fuzzy_angle` (Lecture 9 angle loop only) or `open_loop` (the uncontrolled system: the step is applied as a force).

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

`export_results` writes the comparison of the uncontrolled system and the PID, FLC and LUT cascades on the 1 m step (`results/comparison/`: CSV and LaTeX table rows, step response, angle and force, open-loop fall), the membership functions, control surfaces and rule tables of both FIS (`results/fis/`) and the LUT grid resolution study (`results/lut/`). `tune_pid_cascade` reruns the PID gain search into `results/tuning/`.
