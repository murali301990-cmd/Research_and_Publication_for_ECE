function [fig, ax] = wf_fig(nTiles, ttl, sub, heightIn)
%WF_FIG Figure with N stacked tiles in the handbook style (10 in wide).
if nargin < 4, heightIn = 1.9 + 2.1*nTiles; end
c = wf_c();
fig = figure('Visible', 'off', 'Color', 'w', 'Units', 'inches', 'Position', [0.5 0.5 10 heightIn]);
tl = tiledlayout(fig, nTiles, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, ttl, 'FontName', 'Segoe UI', 'FontSize', 14, 'FontWeight', 'bold', 'Color', c.ink, 'Interpreter', 'tex');
subtitle(tl, sub, 'FontName', 'Segoe UI', 'FontSize', 10, 'Color', c.gray, 'Interpreter', 'tex');
ax = gobjects(nTiles, 1);
for k = 1:nTiles
    ax(k) = nexttile(tl); hold(ax(k), 'on');
    set(ax(k), 'FontName', 'Segoe UI', 'FontSize', 10, 'LineWidth', 0.8, 'Box', 'off', ...
        'XGrid', 'on', 'YGrid', 'on', 'GridAlpha', 0.12, 'TickDir', 'out', ...
        'XColor', [0.3 0.33 0.38], 'YColor', [0.3 0.33 0.38]);
end
end
