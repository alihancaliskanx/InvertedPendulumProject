classdef AppGraphicsTest < matlab.unittest.TestCase

    properties
        fis
    end

    methods (TestClassSetup)
        function setupFis(tc)
            add_project_paths();
            tc.fis = readfis('linear_angle.fis');
        end
    end

    methods (Test)
        function ruleGridMatchesRuleList(tc)
            [G, row_names, col_names] = fis_rule_grid(tc.fis);
            tc.verifySize(G, [5 5]);
            names = ["neglarge" "negsmall" "zero" "possmall" "poslarge"];
            tc.verifyEqual(row_names, names);
            tc.verifyEqual(col_names, names);
            out = [tc.fis.Outputs(1).MembershipFunctions.Name];
            for rule = tc.fis.Rules
                tc.verifyEqual(G(rule.Antecedent(1), rule.Antecedent(2)), out(rule.Consequent));
            end
            tc.verifyEqual(G([1 5 13 21 25]), ["poslarge" "zero" "zero" "zero" "neglarge"]);
        end

        function activeCellFollowsInput(tc)
            [cell, w] = fis_active_cell(tc.fis, [0 0]);
            tc.verifyEqual(cell, [3 3]);
            tc.verifySize(w, [5 5]);
            tc.verifyEqual(w(3, 3), 1, 'AbsTol', 1e-12);

            cell = fis_active_cell(tc.fis, [-1.45 -0.72]);
            tc.verifyEqual(cell, [1 1]);

            x = [0.3 -0.1];
            [cell, w] = fis_active_cell(tc.fis, x);
            tc.verifyEqual(cell, [3 3]);
            tc.verifyGreaterThanOrEqual(w, 0);
            tc.verifyLessThanOrEqual(w, 1);
            mf1 = tc.fis.Inputs(1).MembershipFunctions(4);
            mf2 = tc.fis.Inputs(2).MembershipFunctions(2);
            tc.verifyEqual(w(4, 2), min(evalmf(mf1, x(1)), evalmf(mf2, x(2))), 'AbsTol', 1e-12);
            tc.verifyGreaterThan(w(4, 2), 0);
        end

        function activeCellClipsInput(tc)
            cell = fis_active_cell(tc.fis, [5 -5]);
            tc.verifyEqual(cell, [5 1]);
        end

        function surfaceMatchesGensurf(tc)
            ax = tc.uiaxesFixture();
            h = fis_surface_create(ax, tc.fis);
            [X, Y, Z] = gensurf(tc.fis);
            tc.verifyEqual(h.surface.XData, X);
            tc.verifyEqual(h.surface.YData, Y);
            tc.verifyEqual(h.surface.ZData, Z);

            ref = report_figure();
            tc.addTeardown(@() delete(ref));
            ref_ax = axes(ref);
            gensurf(tc.fis);
            ref_surf = findobj(ref_ax, 'Type', 'surface');
            tc.verifyEqual(h.surface.FaceColor, ref_surf.FaceColor);
            tc.verifyEqual(h.surface.EdgeColor, ref_surf.EdgeColor);
            tc.verifyEqual(ax.View, ref_ax.View);
            for lim = ["XLim" "YLim" "ZLim"]
                tc.verifyEqual(ax.(lim), ref_ax.(lim));
            end
            for label = ["XLabel" "YLabel" "ZLabel"]
                tc.verifyEqual(string(ax.(label).String), string(ref_ax.(label).String));
                tc.verifyEqual(ax.(label).FontUnits, ref_ax.(label).FontUnits);
                tc.verifyEqual(ax.(label).FontSize, ref_ax.(label).FontSize);
                tc.verifyEqual(ax.(label).Interpreter, ref_ax.(label).Interpreter);
            end
            tc.verifyEqual(string(ax.XLabel.String), tc.fis.Inputs(1).Name);
            tc.verifyEqual(string(ax.ZLabel.String), tc.fis.Outputs(1).Name);
            tc.verifyEqual([ax.XGrid ax.YGrid ax.ZGrid], [ref_ax.XGrid ref_ax.YGrid ref_ax.ZGrid]);
            tc.verifyEqual(ax.FontUnits, ref_ax.FontUnits);
            tc.verifyEqual(ax.FontSize, ref_ax.FontSize);
            tc.verifyEqual(ax.Box, ref_ax.Box);
        end

        function surfaceRedrawsOnSameAxes(tc)
            ax = tc.uiaxesFixture();
            fis_surface_create(ax, tc.fis);
            view(ax, [10 60]);
            outer = readfis('linear_position.fis');
            h = fis_surface_create(ax, outer);
            [~, ~, Z] = gensurf(outer);
            tc.verifyNumElements(findobj(ax, 'Type', 'surface'), 1);
            tc.verifyNumElements(findobj(ax, 'Type', 'line'), 2);
            tc.verifyEqual(h.surface.ZData, Z);
            tc.verifyEqual(ax.View, [-37.5 30]);
            tc.verifyEqual(string(ax.XLabel.String), outer.Inputs(1).Name);

            fresh = uiaxes(ax.Parent);
            fis_surface_create(fresh, outer);
            tc.verifyEqual(ax.ZLim, fresh.ZLim);
            zlim = ax.ZLim;
            fis_surface_update(h, [1 1]);
            fis_surface_update(h, [-1 -1]);
            tc.verifyEqual(ax.ZLim, zlim);
        end

        function surfaceMarkerFollowsInput(tc)
            ax = tc.uiaxesFixture();
            h = fis_surface_create(ax, tc.fis);
            tc.verifyEqual(marker_point(h), [0 0 evalfis(tc.fis, [0 0])], 'AbsTol', 1e-9);

            x = [0.2 -0.1];
            fis_surface_update(h, x);
            tc.verifyEqual(marker_point(h), [x evalfis(tc.fis, x)], 'AbsTol', 1e-9);
            tc.verifyEqual(h.stem.XData, [x(1) x(1)], 'AbsTol', 1e-12);
            tc.verifyEqual(h.stem.ZData(2), evalfis(tc.fis, x), 'AbsTol', 1e-9);

            fis_surface_update(h, [3 0]);
            tc.verifyEqual(marker_point(h), [pi/2 0 evalfis(tc.fis, [pi/2 0])], 'AbsTol', 1e-9);
        end

        function mfPlotMatchesPlotmf(tc)
            fig = tc.uifigureFixture();
            axs = [uiaxes(fig) uiaxes(fig) uiaxes(fig)];
            h = fis_mf_plot(axs, tc.fis);
            specs = {"input", 1; "input", 2; "output", 1};
            for k = 1:3
                ref = report_figure();
                tc.addTeardown(@() delete(ref));
                ref_ax = axes(ref);
                plotmf(tc.fis, specs{k, :});

                ref_lines = flipud(findobj(ref_ax, 'Type', 'line'));
                lines = flipud(findobj(axs(k), 'Type', 'line'));
                lines = lines(~ismember(lines, h.marker));
                tc.verifyNumElements(lines, numel(ref_lines));
                for i = 1:numel(ref_lines)
                    tc.verifyEqual(lines(i).XData, ref_lines(i).XData, 'AbsTol', 1e-12);
                    tc.verifyEqual(lines(i).YData, ref_lines(i).YData, 'AbsTol', 1e-12);
                    tc.verifyEqual(lines(i).Color, ref_lines(i).Color);
                end

                ref_texts = flipud(findobj(ref_ax, 'Type', 'text'));
                texts = flipud(findobj(axs(k), 'Type', 'text'));
                tc.verifyEqual(string({texts.String}), string({ref_texts.String}));
                tc.verifyEqual(vertcat(texts.Position), vertcat(ref_texts.Position), 'AbsTol', 1e-9);
                tc.verifyEqual(string({texts.HorizontalAlignment}), string({ref_texts.HorizontalAlignment}));
                tc.verifyEqual(string({texts.FontUnits}), string({ref_texts.FontUnits}));
                tc.verifyEqual([texts.FontSize], [ref_texts.FontSize]);

                tc.verifyEqual(axs(k).XLim, ref_ax.XLim, 'AbsTol', 1e-12);
                tc.verifyEqual(axs(k).YLim, ref_ax.YLim);
                tc.verifyEqual(axs(k).FontUnits, ref_ax.FontUnits);
                tc.verifyEqual(axs(k).FontSize, ref_ax.FontSize);
                tc.verifyEqual(axs(k).Box, ref_ax.Box);
                for label = ["XLabel" "YLabel"]
                    tc.verifyEqual(string(axs(k).(label).String), string(ref_ax.(label).String));
                    tc.verifyEqual(axs(k).(label).FontUnits, ref_ax.(label).FontUnits);
                    tc.verifyEqual(axs(k).(label).FontSize, ref_ax.(label).FontSize);
                end
            end
            texts = flipud(findobj(axs(1), 'Type', 'text'));
            tc.verifyEqual(string({texts([1 end]).HorizontalAlignment}), ["left" "right"]);
        end

        function mfPlotRedrawsOnSameAxes(tc)
            fig = tc.uifigureFixture();
            axs = [uiaxes(fig) uiaxes(fig) uiaxes(fig)];
            fis_mf_plot(axs, tc.fis);
            colors = get(flipud(findobj(axs(3), 'Type', 'line')), 'Color');
            fis_mf_plot(axs, readfis('linear_position.fis'));
            tc.verifyNumElements(findobj(axs(1), 'Type', 'line'), 6);
            tc.verifyNumElements(findobj(axs(1), 'Type', 'text'), 5);
            tc.verifyEqual(string(axs(1).XLabel.String), "position_error");
            tc.verifyEqual(get(flipud(findobj(axs(3), 'Type', 'line')), 'Color'), colors);
        end

        function mfMarkersFollowInput(tc)
            fig = tc.uifigureFixture();
            h = fis_mf_plot([uiaxes(fig) uiaxes(fig) uiaxes(fig)], tc.fis);
            tc.verifyEqual(h.marker(1).XData, [0 0]);
            fis_mf_update(h, [0.2 -0.1]);
            tc.verifyEqual([h.marker.XData], [0.2 0.2 -0.1 -0.1], 'AbsTol', 1e-12);
            fis_mf_update(h, [5 -5]);
            tc.verifyEqual([h.marker.XData], [pi/2 pi/2 -pi/4 -pi/4], 'AbsTol', 1e-12);
        end

        function mfAndSurfaceReadOnDarkTheme(tc)
            fig = uifigure('Visible', 'off', 'Theme', 'dark');
            tc.addTeardown(@() delete(fig));
            axs = [uiaxes(fig) uiaxes(fig) uiaxes(fig)];
            fis_mf_plot(axs, tc.fis);
            for t = findobj(axs(1), 'Type', 'text')'
                tc.verifyGreaterThan(mean(t.Color), 0.5);
            end
            tc.verifyGreaterThan(mean(axs(1).XColor), 0.5);
            tc.verifyGreaterThan(mean(axs(1).XLabel.Color), 0.5);

            ax = uiaxes(fig);
            h = fis_surface_create(ax, tc.fis);
            tc.verifyGreaterThan(mean(ax.XColor), 0.5);
            tc.verifyGreaterThan(mean(ax.ZLabel.Color), 0.5);
            tc.verifyEqual(h.marker.Visible, matlab.lang.OnOffSwitchState.on);
            tc.verifyGreaterThan(norm(h.marker.MarkerFaceColor - ax.Color), 0.5);
        end

        function sceneMatchesSimscapePlant(tc)
            ax = tc.uiaxesFixture();
            l = 0.5;
            h = cart_pole_3d_create(ax, l);
            tc.verifyEqual(extent(h.rail), [10 0.3 0.02], 'AbsTol', 1e-12);
            tc.verifyEqual(h.rail.FaceColor, [0.5 0.5 0.5]);
            tc.verifyEqual(extent(h.body), [0.4 0.25 0.15], 'AbsTol', 1e-12);
            tc.verifyEqual(h.body.FaceColor, [0.2 0.4 0.8]);
            tc.verifyEqual(extent(h.rod_body), [0.04 0.04 2*l], 'AbsTol', 1e-12);
            tc.verifyEqual(h.rod_body.FaceColor, [0.8 0.2 0.2]);
            % The Simscape track sits 0.1 m below the cart frame, which is also
            % the hinge frame.
            tc.verifyEqual(mid_z(h.body) - mid_z(h.rail), 0.1, 'AbsTol', 1e-12);
            tc.verifyEqual(h.pivot_z, mid_z(h.body), 'AbsTol', 1e-12);

            tc.verifyNumElements(h.stops, 2);
            stop_x = sort(arrayfun(@(s) mean(s.XData(:)), h.stops));
            tc.verifyEqual(stop_x, [-4.97 4.97], 'AbsTol', 1e-12);
            for stop = h.stops
                tc.verifyEqual(extent(stop), [0.06 0.3 0.08], 'AbsTol', 1e-12);
                tc.verifyEqual(stop.FaceColor, [0.25 0.25 0.25]);
            end
            tc.verifyEqual(string({h.labels.String}), string(-5:5));

            h = cart_pole_3d_create(ax, 0.3, 'TrackLimit', 2);
            tc.verifyEqual(extent(h.rail), [4 0.3 0.02], 'AbsTol', 1e-12);
            tc.verifyEqual(string({h.labels.String}), string(-2:2));
        end

        function cartPoleTipFollowsState(tc)
            ax = tc.uiaxesFixture();
            l = 0.5;
            h = cart_pole_3d_create(ax, l);
            cart_pole_3d_update(h, 1, 0.3);
            tc.verifyEqual(rod_tip(h), [1 + 2*l*sin(0.3), h.pivot_z + 2*l*cos(0.3)], 'AbsTol', 1e-9);
            cart_pole_3d_update(h, -0.4, 0);
            tc.verifyEqual(rod_tip(h), [-0.4, h.pivot_z + 2*l], 'AbsTol', 1e-9);
        end

        function leanLineShowsReference(tc)
            ax = tc.uiaxesFixture();
            l = 0.5;
            h = cart_pole_3d_create(ax, l);
            tc.verifyEqual(h.ref_line.LineStyle, '--');
            tc.verifyEqual(h.ref_line.Color, [0.35 0.35 0.35]);
            cart_pole_3d_update(h, 1, 0.1, 'Ref', 0.2);
            ends = line_ends(h.ref_line);
            tc.verifyEqual(ends(1, :), [1, h.pivot_z], 'AbsTol', 1e-9);
            tc.verifyEqual(ends(2, :), [1 + 2*l*sin(0.2), h.pivot_z + 2*l*cos(0.2)], 'AbsTol', 1e-9);
            cart_pole_3d_update(h, 1.5, -0.1);
            ends = line_ends(h.ref_line);
            tc.verifyEqual(ends(2, :), [1.5 + 2*l*sin(0.2), h.pivot_z + 2*l*cos(0.2)], 'AbsTol', 1e-9);
        end

        function targetPostSitsAtReference(tc)
            ax = tc.uiaxesFixture();
            h = cart_pole_3d_create(ax, 0.5);
            tc.verifyEqual(h.target_post.FaceColor, [0.12 0.17 0.22]);
            tc.verifyEqual(h.target_flag.FaceColor, [0.12 0.17 0.22]);
            cart_pole_3d_update(h, 1, 0, 'Target', 2.5);
            post = world_center(h.target_post);
            tc.verifyEqual(post(1), 2.5, 'AbsTol', 1e-12);
            cart_pole_3d_update(h, 1.2, 0.1);
            post = world_center(h.target_post);
            tc.verifyEqual(post(1), 2.5, 'AbsTol', 1e-12);
        end

        function cameraModes(tc)
            ax = tc.uiaxesFixture();
            h = cart_pole_3d_create(ax, 0.5);
            tc.verifyEqual(ax.Projection, 'perspective');
            % An automatic view angle keeps the whole axes box inside the axes
            % area; a manual one lets the scene spill over neighbouring panels.
            tc.verifyEqual(ax.CameraViewAngleMode, 'auto');
            cart_pole_3d_update(h, 2, 0);
            tc.verifyEqual(ax.CameraTarget(1), 2, 'AbsTol', 1e-12);
            follow_width = diff(ax.XLim);
            tc.verifyLessThan(follow_width, 10);

            cart_pole_3d_camera(h, "overview");
            tc.verifyLessThanOrEqual(ax.XLim(1), -5);
            tc.verifyGreaterThanOrEqual(ax.XLim(2), 5);
            tc.verifyEqual(ax.CameraTarget(1), 0, 'AbsTol', 1e-12);
            tc.verifyEqual(ax.CameraViewAngleMode, 'auto');
            cart_pole_3d_update(h, 3, 0);
            tc.verifyEqual(ax.CameraTarget(1), 0, 'AbsTol', 1e-12);

            cart_pole_3d_camera(h, "follow");
            tc.verifyEqual(ax.CameraTarget(1), 3, 'AbsTol', 1e-12);
            tc.verifyEqual(diff(ax.XLim), follow_width, 'AbsTol', 1e-12);
            tc.verifyError(@() cart_pole_3d_camera(h, "reset"), 'MATLAB:validators:mustBeMember');
        end

        function followSkipsSubpixelMoves(tc)
            ax = tc.uiaxesFixture();
            h = cart_pole_3d_create(ax, 0.5);
            cart_pole_3d_update(h, 2, 0);
            xlim = ax.XLim;
            cart_pole_3d_update(h, 2 + 1e-4, 0.1);
            tc.verifyEqual(ax.XLim, xlim);
            cart_pole_3d_update(h, 2.01, 0);
            tc.verifyEqual(ax.XLim, 2.01 + h.follow_halfwidth*[-1 1], 'AbsTol', 1e-12);
        end

        function sceneTheme(tc)
            ax = tc.uiaxesFixture();
            h = cart_pole_3d_create(ax, 0.5);
            fixed = {h.rail.FaceColor, h.body.FaceColor, h.rod_body.FaceColor};
            tc.verifyLessThan(mean(h.labels(1).Color), 0.5);

            cart_pole_3d_theme(h, "dark");
            tc.verifyEqual(h.target_post.FaceColor, [0.85 0.88 0.92]);
            tc.verifyEqual(h.target_flag.FaceColor, [0.85 0.88 0.92]);
            tc.verifyEqual(h.ref_line.Color, [0.75 0.75 0.75]);
            tc.verifyGreaterThan(mean(h.labels(1).Color), 0.5);
            tc.verifyGreaterThan(mean(h.stops(1).FaceColor), 0.25);
            tc.verifyEqual({h.rail.FaceColor, h.body.FaceColor, h.rod_body.FaceColor}, fixed);

            cart_pole_3d_theme(h, "light");
            tc.verifyEqual(h.target_post.FaceColor, [0.12 0.17 0.22]);
            tc.verifyEqual(h.ref_line.Color, [0.35 0.35 0.35]);
            tc.verifyEqual(h.stops(1).FaceColor, [0.25 0.25 0.25]);
            tc.verifyLessThan(mean(h.labels(1).Color), 0.5);
            tc.verifyError(@() cart_pole_3d_theme(h, "blue"), 'MATLAB:validators:mustBeMember');
        end
    end

    methods
        function fig = uifigureFixture(tc)
            % Light theme, as the exported report figures use.
            fig = uifigure('Visible', 'off', 'Theme', 'light');
            tc.addTeardown(@() delete(fig));
        end

        function ax = uiaxesFixture(tc)
            ax = uiaxes(tc.uifigureFixture());
        end
    end
end

function p = marker_point(h)
p = [h.marker.XData h.marker.YData h.marker.ZData];
end

function p = world_center(obj)
% Centre of the object's bounding box in world coordinates, through every
% hgtransform above it.
c = [mean([min(obj.XData(:)) max(obj.XData(:))]); mean([min(obj.YData(:)) max(obj.YData(:))]); ...
    mean([min(obj.ZData(:)) max(obj.ZData(:))]); 1];
parent = obj.Parent;
while isa(parent, 'matlab.graphics.primitive.Transform')
    c = parent.Matrix*c;
    parent = parent.Parent;
end
p = c(1:3)';
end

function p = world_point(obj, p)
% A point given in the object's own coordinates, in world coordinates.
c = [p(:); 1];
parent = obj.Parent;
while isa(parent, 'matlab.graphics.primitive.Transform')
    c = parent.Matrix*c;
    parent = parent.Parent;
end
p = c(1:3)';
end

function p = rod_tip(h)
p = world_point(h.rod_body, [0 0 max(h.rod_body.ZData(:))]);
p = p([1 3]);
end

function e = line_ends(obj)
% World [x z] of the first and last points of a line.
e = zeros(2, 2);
for k = 1:2
    i = [1 numel(obj.XData)];
    p = world_point(obj, [obj.XData(i(k)) obj.YData(i(k)) obj.ZData(i(k))]);
    e(k, :) = p([1 3]);
end
end

function d = extent(obj)
d = [max(obj.XData(:)) - min(obj.XData(:)), max(obj.YData(:)) - min(obj.YData(:)), ...
    max(obj.ZData(:)) - min(obj.ZData(:))];
end

function z = mid_z(obj)
z = mean([min(obj.ZData(:)) max(obj.ZData(:))]);
end
