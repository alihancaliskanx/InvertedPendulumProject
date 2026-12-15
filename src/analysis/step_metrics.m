function m = step_metrics(t, y, r, fallen)
% Unit step metrics with textbook definitions: overshoot and the 2 % settling
% band are taken relative to the final value, rise time is 10-90 %.
m = struct('unstable', fallen, 'overshoot', NaN, 'rise_time', NaN, ...
    'settling_time', NaN, 'ess', NaN);
if fallen
    return
end
if r(1) ~= 0
    k0 = 1;
else
    k0 = find(r ~= 0, 1);
end
tau = t(k0:end) - t(k0);
% The sign flip makes negative steps look like positive ones while keeping an
% initial undershoot below zero.
s = sign(r(end))*(y(k0:end) - y(k0));
yf = s(end);

m.overshoot = max(0, (max(s) - yf)/abs(yf)*100);
m.rise_time = tau(find(s >= 0.9*yf, 1)) - tau(find(s >= 0.1*yf, 1));
outside = find(abs(s - yf) > 0.02*abs(yf), 1, 'last');
if isempty(outside)
    m.settling_time = 0;
else
    m.settling_time = tau(min(outside + 1, numel(tau)));
end
m.ess = abs(r(end) - y(end));
end
