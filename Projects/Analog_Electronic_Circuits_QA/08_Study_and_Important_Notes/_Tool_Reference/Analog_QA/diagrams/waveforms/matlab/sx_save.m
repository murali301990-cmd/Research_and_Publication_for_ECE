function sx_save(m)
%SX_SAVE Tidy the block layout and save the model to ../models/<name>.slx.
here = fileparts(mfilename('fullpath'));
try, Simulink.BlockDiagram.arrangeSystem(m); catch, end
save_system(m, fullfile(here, '..', 'models', [m '.slx']));
close_system(m, 0);
end
