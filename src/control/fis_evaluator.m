function f = fis_evaluator(fis)
% Function handle f(x) that evaluates a FIS at one input row x as evalfis
% does, about 15 times faster. evalfis costs about 0.14 ms a call, which the
% live preview pays at every RK4 stage. For the form both project FIS have
% (two inputs with linzmf, trimf and linsmf sets, min AND and implication, sum
% aggregation, centroid over evalfis's 101 output samples) the inference runs
% here on precomputed arrays and agrees with evalfis to rounding (5e-14 N on
% the angle FIS); any other FIS is left to evalfis.
if ~supported(fis)
    f = @(x) evalfis(fis, x);
    return
end
range = fis.Outputs(1).Range;
y = linspace(range(1), range(2), 101);
sets = fis.Outputs(1).MembershipFunctions;
Y = zeros(numel(sets), numel(y));
for k = 1:numel(sets)
    Y(k, :) = evalmf(sets(k), y);
end
a = vertcat(fis.Rules.Antecedent);
P.in1 = ramps(fis.Inputs(1));
P.in2 = ramps(fis.Inputs(2));
P.a1 = a(:, 1);
P.a2 = a(:, 2);
P.Y = Y([fis.Rules.Consequent], :);
P.y = y';
P.mid = mean(range);
f = @(x) infer(P, x);
end

function out = infer(P, x)
mu1 = membership(P.in1, x(1));
mu2 = membership(P.in2, x(2));
agg = sum(min(min(mu1(P.a1), mu2(P.a2)), P.Y), 1);
s = sum(agg);
if s > 0
    out = agg*P.y/s;
else
    % evalfis gives the middle of the output range when no rule fires.
    out = P.mid;
end
end

function mu = membership(R, x)
mu = min(min(max((x - R(:, 1)).*R(:, 2), 0), 1), min(max((R(:, 3) - x).*R(:, 4), 0), 1));
end

function R = ramps(var)
% Each set as the smaller of a rising ramp [start 1/width] and a falling ramp
% [end 1/width], each clipped to [0 1]; a ramp from -Inf or to Inf is always 1.
sets = var.MembershipFunctions;
R = zeros(numel(sets), 4);
for k = 1:numel(sets)
    p = sets(k).Parameters;
    switch sets(k).Type
        case "trimf"
            R(k, :) = [p(1) 1/(p(2) - p(1)) p(3) 1/(p(3) - p(2))];
        case "linzmf"
            R(k, :) = [-Inf 1 p(2) 1/(p(2) - p(1))];
        case "linsmf"
            R(k, :) = [p(1) 1/(p(2) - p(1)) Inf 1];
    end
end
end

function ok = supported(fis)
ok = isa(fis, 'mamfis') && numel(fis.Inputs) == 2 && numel(fis.Outputs) == 1 && ...
    fis.AndMethod == "min" && fis.ImplicationMethod == "min" && ...
    fis.AggregationMethod == "sum" && fis.DefuzzificationMethod == "centroid" && ...
    all([fis.Rules.Weight] == 1) && all([fis.Rules.Connection] == 1) && ...
    all(vertcat(fis.Rules.Antecedent) > 0, 'all') && all([fis.Rules.Consequent] > 0);
sets = [fis.Inputs.MembershipFunctions];
for k = 1:numel(sets)
    ok = ok && ismember(sets(k).Type, ["trimf" "linzmf" "linsmf"]) && all(diff(sets(k).Parameters) > 0);
end
end
