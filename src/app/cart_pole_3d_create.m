function h = cart_pole_3d_create(ax, l, opt)
% Cart-pole scene that mirrors multibody_plant (scaffold_project): the track,
% cart and rod have the Simscape sizes and colours, the track centre is 0.1 m
% below the cart centre and the hinge is at the cart centre. Metres, x along
% the track, z up; the rod turns about +y, so a positive angle tips it towards
% +x. Cart, rod, commanded lean and target hang under hgtransform objects, so
% cart_pole_3d_update only changes matrices.
%
% Option 'TrackLimit': track half-length in m, with end stops there (default 5,
% the Simscape track and the monitor's track limit).
%
% Also drawn: a scale with a tick every metre along the front edge of the
% track, a target post with a flag (at x = 0 until cart_pole_3d_update moves
% it) and a dashed line from the pivot for the outer loop's commanded lean
% (upright until moved). The camera starts in the "follow" mode of
% cart_pole_3d_camera and the colours in the "light" theme of
% cart_pole_3d_theme; the axes themselves are hidden.
arguments
    ax
    l (1,1) double {mustBePositive}
    opt.TrackLimit (1,1) double {mustBePositive} = 5
end
cla(ax);
L = opt.TrackLimit;
rail_top = -0.09;
h.ax = ax;
h.pivot_z = 0;
h.rail = box(ax, [-L -0.15 -0.11], [L 0.15 rail_top], [0.5 0.5 0.5]);
h.stops = [box(ax, [-L -0.15 rail_top], [-L+0.06 0.15 rail_top+0.08], [0.25 0.25 0.25]), ...
    box(ax, [L-0.06 -0.15 rail_top], [L 0.15 rail_top+0.08], [0.25 0.25 0.25])];
marks = ceil(-L):floor(L);
line(ax, kron(marks, [1 1 1 NaN]), repmat([-0.1 -0.151 -0.151 NaN], 1, numel(marks)), ...
    repmat([rail_top+1e-3 rail_top+1e-3 -0.11 NaN], 1, numel(marks)), 'Color', [0.2 0.2 0.2]);
for k = 1:numel(marks)
    h.labels(k) = text(ax, marks(k), -0.24, -0.11, sprintf('%g', marks(k)), ...
        'HorizontalAlignment', 'center', 'FontUnits', 'points', 'FontSize', 9, 'Clipping', 'on');
end

h.target = hgtransform('Parent', ax);
post_top = 1.2*l;
[X, Y, Z] = cylinder(0.006, 12);
h.target_post = surface(X, Y + 0.14, rail_top + (post_top - rail_top)*Z, 'Parent', h.target, ...
    'EdgeColor', 'none');
h.target_flag = patch('Parent', h.target, 'XData', [0 0.08 0.08 0], 'YData', 0.14*ones(1, 4), ...
    'ZData', post_top - [0 0 0.08 0.08], 'EdgeColor', 'none');

h.cart = hgtransform('Parent', ax);
h.body = box(h.cart, [-0.2 -0.125 -0.075], [0.2 0.125 0.075], [0.2 0.4 0.8]);
[X, Y, Z] = cylinder(0.015, 16);
surface(X, 0.3*Z - 0.15, Y + h.pivot_z, 'Parent', h.cart, 'FaceColor', [0.15 0.15 0.15], ...
    'EdgeColor', 'none', 'FaceLighting', 'gouraud');
h.rod = hgtransform('Parent', h.cart);
[X, Y] = cylinder([0.02 0.02 0], 24);
h.rod_body = surface(X, Y, 2*l*repmat([0; 1; 1], 1, size(X, 2)), 'Parent', h.rod, ...
    'FaceColor', [0.8 0.2 0.2], 'EdgeColor', 'none', 'FaceLighting', 'gouraud');
h.ref = hgtransform('Parent', h.cart);
% Just in front of the rod, so the rod never hides it.
h.ref_line = line('Parent', h.ref, 'XData', [0 0], 'YData', [-0.04 -0.04], 'ZData', [0 2*l], ...
    'LineStyle', '--', 'LineWidth', 1.5);

h.xlim = [-L-0.3 L+0.3];
h.follow_halfwidth = 2*l + 0.6;

axis(ax, 'equal');
axis(ax, 'off');
ax.YLim = [-0.35 0.35];
ax.ZLim = [-0.12 2*l + 0.25];
ax.Projection = 'perspective';
light(ax, 'Style', 'infinite', 'Position', [1 -2 3]);
light(ax, 'Style', 'infinite', 'Position', [-2 1 1], 'Color', [0.4 0.4 0.4]);
cart_pole_3d_update(h, 0, 0, 'Target', 0, 'Ref', 0);
cart_pole_3d_theme(h, "light");
cart_pole_3d_camera(h, "follow");
end

function p = box(parent, lo, hi, color)
% No edges: in perspective, patch edges were drawn past the clipping box while
% the faces were clipped.
v = [lo; hi];
vertices = [v([1 2 2 1 1 2 2 1], 1), v([1 1 2 2 1 1 2 2], 2), v([1 1 1 1 2 2 2 2], 3)];
faces = [1 2 3 4; 5 6 7 8; 1 2 6 5; 2 3 7 6; 3 4 8 7; 4 1 5 8];
p = patch('Parent', parent, 'Vertices', vertices, 'Faces', faces, 'FaceColor', color, ...
    'EdgeColor', 'none');
end
