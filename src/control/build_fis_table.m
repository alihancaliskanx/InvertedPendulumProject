function t = build_fis_table(fis, n)
% Samples a two-input FIS on an n x n grid over its input ranges for the 2-D
% Lookup Table that replaces its Fuzzy Logic Controller block.
arguments
    fis
    n (1,1) {mustBeInteger, mustBeGreaterThanOrEqual(n, 2)}
end
% Every run and every live preview samples both tables again, about 0.14 s
% each at 65 points, so the last few tables are kept. Any change to the FIS
% or the grid samples it anew.
persistent cache
for k = 1:numel(cache)
    if cache(k).n == n && isequal(cache(k).fis, fis)
        t = cache(k).t;
        return
    end
end
t.bp1 = linspace(fis.Inputs(1).Range(1), fis.Inputs(1).Range(2), n);
t.bp2 = linspace(fis.Inputs(2).Range(1), fis.Inputs(2).Range(2), n);
[i, j] = ndgrid(1:n);
t.table = reshape(evalfis(fis, [t.bp1(i(:)); t.bp2(j(:))]'), n, n);
cache = [struct('fis', fis, 'n', n, 't', t), cache(1:min(end, 7))];
end
