function files = demo_styles()
%DEMO_STYLES Export the same illustrative estimate scan in four styles.
%   FILES = demo_styles() returns paths to four PNGs in outputs/styles.
%   Call after addpath('examples'). Rendering and filesystem errors propagate.

root = fileparts(fileparts(mfilename('fullpath')));
oldPath = path;
restorePath = onCleanup(@() path(oldPath));
addpath(fullfile(root,'src'));
[sequence,result] = example_estimates();
presets = ["paper","presentation","monochrome","diagnostic"];
files = strings(size(presets));
for k = 1:numel(presets)
    style = ttviz.defaultStyle(presets(k));
    files(k) = fullfile(root,'outputs','styles',presets(k)+".png");
    ttviz.export(sequence,result,style,files(k),4);
end
end
