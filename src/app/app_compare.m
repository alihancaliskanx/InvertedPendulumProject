function [T, runs] = app_compare(p)
% Runs the uncontrolled plant and the three cascades on the app's experiment,
% each with its own gains, and tabulates their position steps in the
% comparison format of the brief.
names = ["open_loop" "pid_cascade" "fuzzy_cascade" "lut_cascade"];
M = table();
for k = 1:numel(names)
    p.controller = names(k);
    cfg = app_config(p);
    [row, runs(k)] = compare_controllers(cfg, names(k)); %#ok<AGROW>
    M = [M; row]; %#ok<AGROW>
end
T = removevars(M, "Unstable");
T.Controller = ["Uncontrolled"; "PID"; "FLC"; "LUT"];
T.Comment = comments(M, cfg.monitor.angle_limit);
end

function c = comments(M, angle_limit)
c = repmat("Stable", height(M), 1);
c(isnan(M.SettlingTime_s)) = "Does not settle";
c(M.Unstable) = "Unstable, leaves the track";
c(M.Unstable & M.MaxAngle_rad > angle_limit) = "Unstable, rod falls";
% Unstable and unsettled rows have NaN settling time and are not ranked.
ok = find(~isnan(M.SettlingTime_s));
if isempty(ok)
    return
end
[~, fast] = min(M.SettlingTime_s(ok));
[~, low] = min(M.Overshoot_pct(ok));
if fast == low
    c(ok(fast)) = "Fastest settling, lowest overshoot";
else
    c(ok(fast)) = "Fastest settling";
    c(ok(low)) = "Lowest overshoot";
end
end
