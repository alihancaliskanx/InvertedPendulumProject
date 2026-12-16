function export_fis_figures(out_dir)
% Writes the membership functions, the control surface and the rule table of
% both FIS of the default controller to out_dir.
if ~isfolder(out_dir)
    mkdir(out_dir);
end
cfg = sim_config("linear");
for file = [cfg.controller.fis_inner cfg.controller.fis_outer]
    fis = readfis(file);

    fig = report_figure('Position', [100 100 800 760]);
    tiles = tiledlayout(fig, 3, 1);
    for v = {{'input', 1}, {'input', 2}, {'output', 1}}
        nexttile(tiles);
        plotmf(fis, v{1}{:});
    end
    exportgraphics(fig, fullfile(out_dir, fis.Name + "_mf.png"));
    close(fig);

    fig = report_figure();
    axes(fig);
    gensurf(fis);
    exportgraphics(fig, fullfile(out_dir, fis.Name + "_surface.png"));
    close(fig);

    in1 = [fis.Inputs(1).MembershipFunctions.Name];
    in2 = [fis.Inputs(2).MembershipFunctions.Name];
    out = [fis.Outputs(1).MembershipFunctions.Name];
    table_out = strings(numel(in1), numel(in2));
    for rule = fis.Rules
        table_out(rule.Antecedent(1), rule.Antecedent(2)) = out(rule.Consequent);
    end
    rules = array2table(table_out, 'RowNames', in1, 'VariableNames', in2);
    rules.Properties.DimensionNames{1} = char(fis.Inputs(1).Name);
    writetable(rules, fullfile(out_dir, fis.Name + "_rules.csv"), 'WriteRowNames', true);
end
end
