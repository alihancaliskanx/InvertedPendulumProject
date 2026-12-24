function cart_pole_3d_theme(h, theme)
% Neutral colours of the cart_pole_3d_create scene for a "light" or a "dark"
% figure: target, commanded lean, end stops and scale labels. Track, cart and
% rod keep the Simscape colours.
arguments
    h (1,1) struct
    theme (1,1) string {mustBeMember(theme, ["light" "dark"])}
end
if theme == "dark"
    colors = {[0.85 0.88 0.92], [0.75 0.75 0.75], [0.62 0.62 0.65], [0.85 0.85 0.85]};
else
    colors = {[0.12 0.17 0.22], [0.35 0.35 0.35], [0.25 0.25 0.25], [0.25 0.25 0.25]};
end
set([h.target_post h.target_flag], 'FaceColor', colors{1});
h.ref_line.Color = colors{2};
set(h.stops, 'FaceColor', colors{3});
set(h.labels, 'Color', colors{4});
end
