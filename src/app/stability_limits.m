function limits = stability_limits(p)
% Largest initial rod angle (deg) and largest 0.2 s tip push at 1 s (N) the
% selected controller recovers from, starting at rest at the target, found by
% bisection on the live model. A run of 8 s is recovered when the monitor never
% trips: the rod stays within the angle limit and the cart on the track.
p.step_amplitude = 0;
p.theta0 = 0;
p.push_magnitude = 0;
live = live_init(p);
% Steps coarser than in the live view give the same limits at 0.5 deg and
% 0.5 N resolution and keep the fuzzy cascade under 10 s.
live.h = 1e-2;
limits.theta_max_deg = bisect(@(theta) recovers(live, deg2rad(theta), 0), 90);
limits.push_limit_N = bisect(@(push) recovers(live, 0, push), 200);
end

function lo = bisect(ok, hi)
lo = 0;
while hi - lo > 0.5
    mid = (lo + hi)/2;
    if ok(mid)
        lo = mid;
    else
        hi = mid;
    end
end
end

function ok = recovers(live, angle, push)
live.state(3) = angle;
% Frames 11 and 12 of 0.1 s cover the push from 1 s to 1.2 s.
for k = 1:80
    live = live_step(live, push*(k == 11 || k == 12), 0.1);
    if live.fallen
        break
    end
end
ok = ~live.fallen;
end
