function cart_pole_3d_camera(h, mode)
% Camera of cart_pole_3d_create, in perspective from the front right and above.
%   "follow"    a window of the track around the cart, which
%               cart_pole_3d_update moves with the cart
%   "overview"  the whole track
% The camera itself stays automatic: a manually placed camera let the scene
% spill out of the axes area.
arguments
    h (1,1) struct
    mode (1,1) string {mustBeMember(mode, ["follow" "overview"])}
end
follow = mode == "follow";
h.cart.UserData = follow;
set(h.ax, 'CameraPositionMode', 'auto', 'CameraTargetMode', 'auto', 'CameraViewAngleMode', 'auto', ...
    'CameraUpVectorMode', 'auto');
view(h.ax, [20 15]);
if follow
    h.ax.XLim = h.cart.Matrix(1, 4) + h.follow_halfwidth*[-1 1];
else
    h.ax.XLim = h.xlim;
end
end
