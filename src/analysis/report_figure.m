function fig = report_figure(varargin)
% Invisible figure for exported plots. Exports use the light theme whatever the
% desktop theme is; releases before R2025a have no figure themes.
fig = figure('Visible', 'off', varargin{:});
if isprop(fig, 'Theme')
    fig.Theme = 'light';
end
end
