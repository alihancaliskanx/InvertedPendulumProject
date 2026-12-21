function m = push_metrics(t, y, r, t_push)
% Measures maximum position deviation and 2 % recovery time after a push.
m = struct('max_deviation', NaN, 'recovery_time', NaN);
k0 = find(t >= t_push, 1);
if isempty(k0)
    return
end
tau = t(k0:end) - t_push;
err = abs(y(k0:end) - r(k0:end));
m.max_deviation = max(err);

band = 0.02*abs(r(end));
outside = find(err > band, 1, 'last');
if isempty(outside)
    m.recovery_time = 0;
else
    m.recovery_time = tau(min(outside + 1, numel(tau)));
end
if m.recovery_time > 0.8*tau(end)
    m.recovery_time = NaN;
end
end
