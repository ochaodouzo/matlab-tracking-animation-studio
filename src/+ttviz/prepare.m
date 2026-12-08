function model = prepare(sequence, result, style)
%PREPARE Validate scans and project replay layers without opening a figure.
%   MODEL = ttviz.prepare(S,R,STYLE) accepts a TrackingSequence-v1 struct,
%   optional result (use [] to omit), and a defaultStyle. MODEL contains
%   per-scan points, histories with NaN gaps, and fixed limits. Malformed
%   data raise ttviz:InvalidSequence, InvalidResult, or InvalidCovariance.

arguments
    sequence
    result = []
    style = ttviz.defaultStyle()
end
validateStyle(style);
if ~isscalar(sequence) || ~isstruct(sequence) || ~all(isfield(sequence, {'meta','time','measurements'}))
    error('ttviz:InvalidSequence', 'The sequence needs meta, time and measurements.');
end
meta = sequence.meta;
if ~isstruct(meta) || ~isscalar(meta) || ~all(isfield(meta, {'schemaVersion','frame','stateLayout','units'})) || ...
        ~isequal(string(meta.schemaVersion),"1.0") || ~isequal(string(meta.frame),"Cartesian2D") || ...
        ~isequal(erase(string(meta.stateLayout)," "),"[px;py;vx;vy]") || ...
        ~isstruct(meta.units) || ~isscalar(meta.units) || ~all(isfield(meta.units,{'position','time'})) || ...
        ~isequal(string(meta.units.position),"m") || ~isequal(string(meta.units.time),"s")
    error('ttviz:InvalidSequence', 'Use Cartesian TrackingSequence-v1 states in metres and time in seconds.');
end
if isfield(meta,'measurementDimension') && ~isequal(meta.measurementDimension,2)
    error('ttviz:InvalidSequence', 'This renderer supports two measurement coordinates.');
end
if isfield(meta.units,'measurement') && ~isequal(string(meta.units.measurement),"m")
    error('ttviz:InvalidSequence', 'Measurement coordinates must be in metres.');
end
time = sequence.time;
if ~isnumeric(time) || ~isreal(time) || ~isrow(time) || isempty(time) || ...
        any(~isfinite(time)) || any(diff(double(time)) <= 0)
    error('ttviz:InvalidSequence', 'Time must be a finite, strictly increasing row in seconds.');
end
model.time = double(time);
count = numel(time);
model.name = 'Tracking replay';
if isfield(meta,'config') && isstruct(meta.config) && isscalar(meta.config) && isfield(meta.config,'name')
    value = meta.config.name;
    if (isStringScalar(value) || (ischar(value) && isrow(value))) && strlength(value) > 0
        name = char(replace(string(value), '_', ' '));
        name(1) = upper(name(1));
        model.name = name;
    end
end
positionMap = [eye(2), zeros(2)];
H = positionMap;
if isfield(sequence,'sensor')
    if ~isstruct(sequence.sensor) || ~isscalar(sequence.sensor)
        error('ttviz:InvalidSequence', 'sensor must be a scalar struct.');
    end
    if isfield(sequence.sensor,'H')
        H = sequence.sensor.H;
    end
end
if ~isnumeric(H) || ~isreal(H) || ~isequal(size(H),[2 4]) || any(~isfinite(H(:)))
    error('ttviz:InvalidSequence', 'sensor.H must be a finite real 2-by-4 matrix.');
end
H = double(H);
model.isPosition = isequal(H,positionMap);
model.measurements = readCells(sequence,'measurements',count,'ttviz:InvalidSequence');
model.hasOracle = isfield(sequence,'oracle');
model.oracle = readCells(sequence,'oracle',count,'ttviz:InvalidSequence');
truth = readCells(sequence,'truth',count,'ttviz:InvalidSequence');
model.truth = projectObjects(truth,H,true,true,style);
for k = 1:count
    z = model.measurements{k};
    if ~isnumeric(z) || ~isreal(z) || ~ismatrix(z) || size(z,1) ~= 2 || any(~isfinite(z(:)))
        error('ttviz:InvalidSequence', 'Scan %d needs finite 2-by-N measurements.', k);
    end
    model.measurements{k} = double(z);
    if model.hasOracle
        ids = model.oracle{k};
        if ~isnumeric(ids) || ~isreal(ids) || ~(isrow(ids) || isempty(ids)) || numel(ids) ~= size(z,2) || ...
                any(~isfinite(ids) | ids < 0 | ids > flintmax | ids ~= fix(ids))
            error('ttviz:InvalidSequence', 'Scan %d has invalid measurement source labels.', k);
        end
        if isfield(sequence,'truth') && ~all(ismember(ids(ids>0), model.truth.frames{k}.ids))
            error('ttviz:InvalidSequence', 'Scan %d refers to an absent truth ID.', k);
        end
    end
end
estimates = cell(1,count);
persistentIDs = false;
if ~isempty(result)
    if ~isstruct(result) || ~isscalar(result) || ~isfield(result,'estimates')
        error('ttviz:InvalidResult', 'Supply a scalar result with an estimates cell row.');
    end
    estimates = readCells(result,'estimates',count,'ttviz:InvalidResult');
    if isfield(result,'idsPersistent')
        persistentIDs = result.idsPersistent;
        if ~islogical(persistentIDs) || ~isscalar(persistentIDs)
            error('ttviz:InvalidResult', 'result.idsPersistent must be a logical scalar.');
        end
    end
end
model.estimates = projectObjects(estimates,H,false,persistentIDs,style);
model.axisLimits = style.axisLimits;
if isempty(model.axisLimits)
    model.axisLimits = replayLimits(model,style);
end
end

function values = readCells(record,name,count,errorID)
if isfield(record,name)
    values = record.(name);
    if ~iscell(values) || ~isequal(size(values),[1 count])
        error(errorID, '%s must be a 1-by-%d cell array.', name, count);
    end
else
    values = cell(1,count);
end
end
