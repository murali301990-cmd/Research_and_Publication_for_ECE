function wf_save(fig, name)
%WF_SAVE Export the figure as ../<name>.png, 1600 px wide.
here = fileparts(mfilename('fullpath'));
exportgraphics(fig, fullfile(here, '..', [name '.png']), 'Resolution', 160, 'BackgroundColor', 'white');
close(fig);
end
