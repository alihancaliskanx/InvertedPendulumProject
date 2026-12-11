function draw_linear_pendulum(ax, pos, angle, Fd, l)
cart_w = 0.4;
cart_h = 0.2;
cla(ax);
hold(ax, 'on');
marks = floor(pos - 3):0.5:ceil(pos + 3);
plot(ax, marks([1 end]), [0 0], 'k-', 'LineWidth', 1);
plot(ax, marks, zeros(size(marks)), 'k|', 'MarkerSize', 8);
rectangle(ax, 'Position', [pos - cart_w/2, 0, cart_w, cart_h], ...
    'FaceColor', [0.3 0.45 0.7], 'EdgeColor', 'none');
pivot = [pos, cart_h];
tip = pivot + 2*l*[sin(angle), cos(angle)];
plot(ax, [pivot(1) tip(1)], [pivot(2) tip(2)], '-', 'LineWidth', 4, 'Color', [0.85 0.4 0.1]);
plot(ax, pivot(1), pivot(2), 'ko', 'MarkerFaceColor', 'k');
if Fd ~= 0
    arrow = 0.3*sign(Fd);
    quiver(ax, tip(1) - arrow, tip(2), arrow, 0, 0, 'r', 'LineWidth', 2, 'MaxHeadSize', 2);
end
hold(ax, 'off');
end
