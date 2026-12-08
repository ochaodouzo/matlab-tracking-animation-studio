function validateStyle(style)
baseline = ttviz.defaultStyle();
if ~isstruct(style) || ~isscalar(style) || ...
        ~isequal(sort(fieldnames(style)), sort(fieldnames(baseline)))
    error('ttviz:InvalidStyle', 'Start with a style returned by ttviz.defaultStyle.');
end
fields = fieldnames(baseline);
for i = 1:numel(fields)
    name = fields{i};
    if startsWith(name, 'show') && ~(islogical(style.(name)) && isscalar(style.(name)))
        error('ttviz:InvalidStyle', '%s must be a logical scalar.', name);
    end
end
colorFields = {'palette','background','foreground','measurementColor','clutterColor','estimateColor'};
for i = 1:numel(colorFields)
    c = style.(colorFields{i});
    if ~isnumeric(c) || ~isreal(c) || ~ismatrix(c) || size(c,2) ~= 3 || isempty(c) || ...
            any(~isfinite(c(:)) | c(:) < 0 | c(:) > 1) || (i ~= 1 && size(c,1) ~= 1)
        error('ttviz:InvalidStyle', '%s requires RGB values in [0,1].', colorFields{i});
    end
end
for name = ["truthLineStyle", "estimateLineStyle"]
    value = style.(name);
    if ~((ischar(value) && isrow(value)) || isStringScalar(value)) || ...
            ~ismember(string(value), ["-","--",":","-."])
        error('ttviz:InvalidStyle', 'Unsupported line style for %s.', name);
    end
end
for name = ["frameRate","frameStep","lineWidth","fontSize","confidence"]
    v = style.(name);
    if ~isnumeric(v) || ~isreal(v) || ~isscalar(v) || ~isfinite(v) || v <= 0
        error('ttviz:InvalidStyle', '%s must be a positive finite scalar.', name);
    end
end
if style.frameStep ~= fix(style.frameStep) || style.confidence >= 1
    error('ttviz:InvalidStyle', 'Use an integer scan step and confidence strictly between 0 and 1.');
end
v = style.axisLimits;
if ~isempty(v) && (~isnumeric(v) || ~isreal(v) || ~isequal(size(v), [1 4]) || ...
        any(~isfinite(v)) || v(1) >= v(2) || v(3) >= v(4))
    error('ttviz:InvalidStyle', 'axisLimits must be [xmin xmax ymin ymax] with increasing bounds.');
end
end
