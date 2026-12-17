function wf_mark(ax, x, y, n, txt, dx, dy, col)
%WF_MARK Numbered key point: a circle on the curve plus a callout label.
%   DX, DY are label offsets as fractions of the axis ranges.
%   Call it after the axis limits are final.
c = wf_c();
if nargin < 8, col = c.blue; end
xl = xlim(ax); yl = ylim(ax);
lx = x + dx*diff(xl); ly = y + dy*diff(yl);
if dx > 0, ha = 'left'; elseif dx < 0, ha = 'right'; else, ha = 'center'; end
plot(ax, [x lx], [y ly], '-', 'Color', [col 0.55], 'LineWidth', 0.9, 'HandleVisibility', 'off');
plot(ax, x, y, 'o', 'MarkerSize', 7.5, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', col, ...
    'LineWidth', 1.8, 'HandleVisibility', 'off');
text(ax, lx, ly, [char(9311 + n) '  ' txt], 'FontName', 'Segoe UI', 'FontSize', 10, ...
    'BackgroundColor', 'w', 'EdgeColor', col, 'Margin', 3, 'Color', c.ink, 'LineWidth', 0.8, ...
    'HorizontalAlignment', ha, 'VerticalAlignment', 'middle', 'Interpreter', 'none');
end
