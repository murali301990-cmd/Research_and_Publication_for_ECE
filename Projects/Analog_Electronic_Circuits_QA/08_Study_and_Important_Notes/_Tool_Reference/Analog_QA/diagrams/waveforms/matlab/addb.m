function b = addb(mdl, lib, name, varargin)
%ADDB Add a library block to a model and set its parameters.
b = [mdl '/' name];
add_block(lib, b);
if ~isempty(varargin), set_param(b, varargin{:}); end
end
