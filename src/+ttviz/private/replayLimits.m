function limits = replayLimits(model,style)
low = [Inf; Inf];
high = [-Inf; -Inf];
for k = 1:numel(model.time)
    measurements = zeros(2,0);
    truth = zeros(2,0);
    estimates = zeros(2,0);
    if style.showMeasurements
        measurements = model.measurements{k};
        if model.hasOracle && ~style.showClutter
            measurements = measurements(:,model.oracle{k} > 0);
        end
    end
    if style.showTruth
        truth = model.truth.frames{k}.xy;
    end
    if style.showEstimates
        frame = model.estimates.frames{k};
        estimates = [frame.xy, frame.regions{:}];
    end
    positions = [measurements, truth, estimates];
    if ~isempty(positions)
        low = min(low,min(positions,[],2));
        high = max(high,max(positions,[],2));
    end
end
if any(~isfinite(low))
    limits = [-1 1 -1 1];
    return
end
margin = max(1,0.05*(high-low));
limits = [low(1)-margin(1), high(1)+margin(1), low(2)-margin(2), high(2)+margin(2)];
end
