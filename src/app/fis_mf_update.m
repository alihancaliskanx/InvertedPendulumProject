function fis_mf_update(h, x)
% Moves the input marker lines of fis_mf_plot to the scaled input x, clipped to
% the input ranges.
x = min(max(x(:)', h.range(:, 1)'), h.range(:, 2)');
for k = 1:2
    h.marker(k).XData = [x(k) x(k)];
end
end
