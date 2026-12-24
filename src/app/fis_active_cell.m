function [cell, w] = fis_active_cell(fis, x)
% Firing strengths of the rules of a two-input FIS at the scaled input x,
% arranged like fis_rule_grid, and the [row col] of the strongest rule. Ties go
% to the first cell in column-major order. Inputs are clipped to their ranges.
range = vertcat(fis.Inputs.Range);
x = min(max(x(:)', range(:, 1)'), range(:, 2)');
[~, ~, ~, ~, firing] = evalfis(fis, x);
w = zeros(numel(fis.Inputs(1).MembershipFunctions), numel(fis.Inputs(2).MembershipFunctions));
for k = 1:numel(fis.Rules)
    a = fis.Rules(k).Antecedent;
    w(a(1), a(2)) = firing(k);
end
[~, k] = max(w(:));
[row, col] = ind2sub(size(w), k);
cell = [row col];
end
