function ch01_keep(mdl, n)
%CH01_KEEP  Saves the finished state of a step as models/ch01_stepN.slx. The file of the user is never touched.
tmp = fullfile(tempname, [mdl '.slx']);   mkdir(fileparts(tmp));   save_system(mdl, tmp);
copyfile(tmp, fullfile(fileparts(mfilename('fullpath')), 'models', sprintf('ch01_step%d.slx', n)));
end
