function wf_hline(ax, y, txt, col, where)
%WF_HLINE Dashed reference level with a small label at the right (or left) edge.
c = wf_c();
if nargin < 4 || isempty(col), col = c.gray; end
if nargin < 5, where = 'right'; end
yline(ax, y, '--', 'Color', col, 'LineWidth', 1, 'HandleVisibility', 'off');
xl = xlim(ax);
if strcmp(where, 'right'), x = xl(2); ha = 'right'; else, x = xl(1); ha = 'left'; end
text(ax, x, y, [' ' txt ' '], 'FontName', 'Segoe UI', 'FontSize', 9, 'Color', col, ...
    'HorizontalAlignment', ha, 'VerticalAlignment', 'bottom', 'Interpreter', 'none');
end
