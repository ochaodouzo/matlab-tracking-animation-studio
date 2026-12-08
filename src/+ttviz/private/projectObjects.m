function group = projectObjects(scans,H,isTruth,persistentIDs,style)
count = numel(scans);
group.frames = cell(1,count);
frameIDs = cell(1,count);
group.maxCount = 0;
errorID = 'ttviz:InvalidResult';
if isTruth
    errorID = 'ttviz:InvalidSequence';
end
for k = 1:count
    objects = scans{k};
    n = numel(objects);
    if n > 0 && (~isstruct(objects) || ~isvector(objects) || ~isfield(objects,'x'))
        error(errorID, 'Objects on scan %d need a state field x.', k);
    end
    frame.xy = zeros(2,n);
    frame.ids = nan(1,n);
    frame.regions = cell(1,n);
    for j = 1:n
        object = objects(j);
        x = object.x;
        if ~isnumeric(x) || ~isreal(x) || ~isequal(size(x),[4 1]) || any(~isfinite(x))
            error(errorID, 'Invalid 4-by-1 state on scan %d.', k);
        end
        frame.xy(:,j) = H * double(x);
        if any(~isfinite(frame.xy(:,j)))
            error(errorID, 'State projection overflow on scan %d.', k);
        end
        if isfield(object,'id') && ~isempty(object.id)
            id = object.id;
            if ~isnumeric(id) || ~isreal(id) || ~isscalar(id) || ~isfinite(id) || ...
                    id <= 0 || id > flintmax || id ~= fix(id)
                error(errorID, 'Object IDs must be positive exact integers on scan %d.', k);
            end
            frame.ids(j) = double(id);
        elseif isTruth
            error(errorID, 'Truth on scan %d needs an ID.', k);
        end
        if ~isTruth && isfield(object,'P') && ~isempty(object.P)
            [~, vectors, values] = checkedCovariance(object.P,4);
            if style.showCovariance && style.showEstimates
                factor = H * (vectors .* sqrt(values).');
                contour = ttviz.covarianceEllipse(factor*factor.', style.confidence);
                frame.regions{j} = frame.xy(:,j) + contour;
            end
        end
    end
    ids = frame.ids(isfinite(frame.ids));
    if persistentIDs && numel(unique(ids)) ~= numel(ids)
        error(errorID, 'Repeated persistent object ID on scan %d.', k);
    end
    frameIDs{k} = ids;
    group.frames{k} = frame;
    group.maxCount = max(group.maxCount,n);
end
group.ids = zeros(1,0);
if persistentIDs
    group.ids = unique([frameIDs{:}], 'stable');
end
group.history = nan(2,count,numel(group.ids));
for k = 1:count
    frame = group.frames{k};
    [known, columns] = ismember(frame.ids,group.ids);
    group.frames{k}.columns = columns;
    if any(known)
        group.history(:,k,columns(known)) = reshape(frame.xy(:,known),2,1,[]);
    end
end
end
