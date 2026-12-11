function fis = build_lecture9_fis()
% Fuzzy PD controller for the cart-pole from Lecture 9
% (Passino and Yurkovich, Fuzzy Control, Chapter 2).
% Sum aggregation reproduces the book's center of gravity, which weights each
% implied set by its own area instead of taking the area of their union.
fis = mamfis('Name', 'linear_angle', 'AndMethod', 'min', 'ImplicationMethod', 'min', ...
    'AggregationMethod', 'sum', 'DefuzzificationMethod', 'centroid');
fis = add_input(fis, 'error', pi/4);
fis = add_input(fis, 'change_in_error', pi/8);

fis = addOutput(fis, [-30 30], 'Name', 'force');
names = ["neglarge" "negsmall" "zero" "possmall" "poslarge"];
for k = 1:5
    c = 10*(k - 3);
    fis = addMF(fis, 'force', 'trimf', [c-10 c c+10], 'Name', names(k));
end

[i, j] = ndgrid(-2:2, -2:2);
out = min(max(-(i + j), -2), 2);
fis = addRule(fis, [i(:)+3, j(:)+3, out(:)+3, ones(25, 2)]);
end

function fis = add_input(fis, name, step)
fis = addInput(fis, [-2*step 2*step], 'Name', name);
fis = addMF(fis, name, 'linzmf', [-2*step -step], 'Name', "neglarge");
fis = addMF(fis, name, 'trimf', [-2*step -step 0], 'Name', "negsmall");
fis = addMF(fis, name, 'trimf', [-step 0 step], 'Name', "zero");
fis = addMF(fis, name, 'trimf', [0 step 2*step], 'Name', "possmall");
fis = addMF(fis, name, 'linsmf', [step 2*step], 'Name', "poslarge");
end
