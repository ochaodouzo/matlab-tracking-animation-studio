function files = run_demo(openPlayer)
%RUN_DEMO Replay the bundled crossing and write a GIF and a crossing snapshot.
%   FILES = RUN_DEMO() returns the output paths and opens the player in a
%   MATLAB desktop session. RUN_DEMO(false) runs headlessly. Import, graphics
%   and filesystem errors propagate to the caller.

arguments
    openPlayer (1,1) logical = usejava('desktop')
end
root = fileparts(mfilename('fullpath'));
oldPath = path;
restorePath = onCleanup(@() path(oldPath));
addpath(fullfile(root, 'src'));
sequence = ttviz.loadSequence(fullfile(root, 'assets', 'demo_sequence.mat'));
style = ttviz.defaultStyle("paper");
scans = round(linspace(1, numel(sequence.time), 30));
crossingScan = 41;
[~, nearest] = min(abs(scans-crossingScan));
scans(nearest) = crossingScan;
files.gif = fullfile(root, 'outputs', 'crossing.gif');
files.png = fullfile(root, 'outputs', 'crossing.png');
ttviz.export(sequence, [], style, files.gif, scans);
ttviz.export(sequence, [], style, files.png, crossingScan);
if openPlayer
    ttviz.play(sequence, [], style, true);
end
fprintf('Wrote %s (%d frames)\nWrote %s (scan 41)\n', files.gif, numel(scans), files.png);
end
