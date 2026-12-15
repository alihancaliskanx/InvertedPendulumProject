function fis = build_position_fis()
% Outer-loop fuzzy PD controller: cart position error and its change give the
% rod angle reference for the Lecture 9 inner loop. The rule table is the
% Lecture 9 table with the opposite sign, because a target to the right needs
% the rod to lean right.
fis = mamfis('Name', 'linear_position', 'AndMethod', 'min', 'ImplicationMethod', 'min', ...
    'AggregationMethod', 'sum', 'DefuzzificationMethod', 'centroid');
fis = add_input(fis, 'position_error');
fis = add_input(fis, 'change_in_position_error');

fis = addOutput(fis, [-1.5 1.5], 'Name', 'angle_reference');
names = ["neglarge" "negsmall" "zero" "possmall" "poslarge"];
for k = 1:5
    c = 0.5*(k - 3);
    fis = addMF(fis, 'angle_reference', 'trimf', [c-0.5 c c+0.5], 'Name', names(k));
end

[i, j] = ndgrid(-2:2, -2:2);
out = min(max(i + j, -2), 2);
fis = addRule(fis, [i(:)+3, j(:)+3, out(:)+3, ones(25, 2)]);
end

function fis = add_input(fis, name)
fis = addInput(fis, [-1 1], 'Name', name);
fis = addMF(fis, name, 'linzmf', [-1 -0.5], 'Name', "neglarge");
fis = addMF(fis, name, 'trimf', [-1 -0.5 0], 'Name', "negsmall");
fis = addMF(fis, name, 'trimf', [-0.5 0 0.5], 'Name', "zero");
fis = addMF(fis, name, 'trimf', [0 0.5 1], 'Name', "possmall");
fis = addMF(fis, name, 'linsmf', [0.5 1], 'Name', "poslarge");
end
