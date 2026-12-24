function [G, row_names, col_names] = fis_rule_grid(fis)
% Rule table of a two-input FIS: G(i, j) is the output set of the rule whose
% antecedent is set i of input 1 and set j of input 2.
row_names = [fis.Inputs(1).MembershipFunctions.Name];
col_names = [fis.Inputs(2).MembershipFunctions.Name];
out = [fis.Outputs(1).MembershipFunctions.Name];
G = strings(numel(row_names), numel(col_names));
for rule = fis.Rules
    G(rule.Antecedent(1), rule.Antecedent(2)) = out(rule.Consequent);
end
end
