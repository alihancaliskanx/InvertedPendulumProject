function cart_pole_3d_update(h, pos, angle, opt)
% Moves the cart of cart_pole_3d_create to pos (m) and turns the rod to angle
% (rad).
%
% Options, each left where it is when omitted:
%   'Target'  x of the target post (m)
%   'Ref'     commanded lean of the outer loop (rad), drawn as a dashed line
%             from the pivot
%
% In the "follow" camera mode of cart_pole_3d_camera the view moves with the
% cart.
arguments
    h (1,1) struct
    pos (1,1) double
    angle (1,1) double
    opt.Target (1,1) double = NaN
    opt.Ref (1,1) double = NaN
end
h.cart.Matrix = [1 0 0 pos; 0 1 0 0; 0 0 1 0; 0 0 0 1];
h.rod.Matrix = turn(angle, h.pivot_z);
if ~isnan(opt.Target)
    h.target.Matrix = [1 0 0 opt.Target; 0 1 0 0; 0 0 1 0; 0 0 0 1];
end
if ~isnan(opt.Ref)
    h.ref.Matrix = turn(opt.Ref, h.pivot_z);
end
% New limits redraw the whole axes, about 17 ms against 3 ms for a frame
% that only moves the cart, so the view stays put while the cart is off its
% centre by less than 1/2000 of the window, under a pixel.
if h.cart.UserData
    if abs(pos - mean(h.ax.XLim)) > h.follow_halfwidth/1000
        h.ax.XLim = pos + h.follow_halfwidth*[-1 1];
    end
end
end

function M = turn(a, z)
% Rotation about +y, which tips +z towards +x, about the pivot at height z.
c = cos(a);
s = sin(a);
M = [c 0 s 0; 0 1 0 0; -s 0 c z; 0 0 0 1];
end
