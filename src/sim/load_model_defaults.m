function load_model_defaults()
% InitFcn of pendulum_sim: lets the model run from the Simulink editor. Missing
% variables get the sim_config defaults; values already in the base workspace
% are kept so they can be edited before pressing Run, but only if they have
% the expected shape, so a leftover variable of the same name from other work
% or a misspelled struct field is reported instead of silently used.
vars = model_variables(sim_config("linear"));
names = fieldnames(vars);
for k = 1:numel(names)
    name = names{k};
    if ~evalin('base', sprintf('exist(''%s'', ''var'')', name))
        assignin('base', name, vars.(name));
    elseif ~fits(evalin('base', name), vars.(name), name)
        error('pendulum:badWorkspaceVariable', ...
            'Workspace variable "%s" does not have the form pendulum_sim expects. Clear it (clear %s) to use the default.', ...
            name, name);
    end
end
end

function ok = fits(value, default, name)
ok = strcmp(class(value), class(default));
if ok && name == "dist_signal"
    % The push table grows with the number of pushes.
    ok = size(value, 2) == size(default, 2);
elseif ok && any(name == ["lut_inner" "lut_outer"])
    % Any grid size runs, as long as the table matches its breakpoints.
    ok = isempty(setxor(fieldnames(value), fieldnames(default))) && ...
        isequal(size(value.table), [numel(value.bp1) numel(value.bp2)]);
    return
elseif ok
    ok = isequal(size(value), size(default));
end
if ok && isstruct(default)
    fields = fieldnames(default);
    ok = isempty(setxor(fieldnames(value), fields));
    for k = 1:numel(fields)
        ok = ok && fits(value.(fields{k}), default.(fields{k}), fields{k});
    end
end
end
