function sl(mdl, src, dst, dstPort)
%SL Connect a Simulink signal from block SRC (output 1) to input DSTPORT of DST.
if nargin < 4, dstPort = 1; end
add_line(mdl, [src '/1'], sprintf('%s/%d', dst, dstPort), 'autorouting', 'on');
end
