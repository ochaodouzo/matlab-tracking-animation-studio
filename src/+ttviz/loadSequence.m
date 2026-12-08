function [sequence, result] = loadSequence(filename)
%LOADSEQUENCE Load a TrackingSequence-v1 MAT and an optional result.
%   [S,R] = ttviz.loadSequence(FILE) reads variables sequence and result.
%   R is [] if absent. A missing sequence raises ttviz:InvalidFile.
%   prepare, play and export validate the contents before using them.

arguments
    filename (1,1) string
end
names = who('-file', filename);
if ~ismember('sequence', names)
    error('ttviz:InvalidFile', 'The MAT file must contain a variable named sequence.');
end
selected = intersect({'sequence', 'result'}, names);
data = load(filename, selected{:});
sequence = data.sequence;
result = [];
if isfield(data, 'result')
    result = data.result;
end
end
