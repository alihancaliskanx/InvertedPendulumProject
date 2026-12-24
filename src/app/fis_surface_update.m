function fis_surface_update(h, x)
% Moves the operating-point marker of fis_surface_create to the scaled input x,
% clipped to the input ranges.
x = min(max(x(:)', h.range(:, 1)'), h.range(:, 2)');
z = evalfis(h.fis, x);
set(h.marker, 'XData', x(1), 'YData', x(2), 'ZData', z);
set(h.stem, 'XData', x([1 1]), 'YData', x([2 2]), 'ZData', [h.floor z]);
end
