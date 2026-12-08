function updateFrame(scene,model,style,k)
z = model.measurements{k};
hits = true(1,size(z,2));
if model.hasOracle
    hits = model.oracle{k} > 0;
end
if style.showMeasurements
    set(scene.measurements,'XData',z(1,hits),'YData',z(2,hits));
    if style.showClutter
        set(scene.clutter,'XData',z(1,~hits),'YData',z(2,~hits));
    end
end
drawObjects(scene.truth,model.truth,k,'T');
drawObjects(scene.estimates,model.estimates,k,'E');
scene.caption.String = sprintf('Scan %d / %d     |     t = %g s',k,numel(model.time),model.time(k));
end

function drawObjects(layer,group,k,prefix)
frame = group.frames{k};
for j = 1:numel(layer.trails)
    set(layer.trails(j),'XData',group.history(1,1:k,j),'YData',group.history(2,1:k,j));
end
for j = 1:numel(layer.points)
    if j > size(frame.xy,2)
        set(layer.points(j),'XData',NaN,'YData',NaN);
        if ~isempty(layer.labels)
            layer.labels(j).String = '';
        end
        if ~isempty(layer.regions)
            set(layer.regions(j),'XData',NaN,'YData',NaN);
        end
        continue
    end
    xy = frame.xy(:,j);
    color = layer.colors(max(1,frame.columns(j)),:);
    set(layer.points(j),'XData',xy(1),'YData',xy(2),'Color',color);
    if ~isempty(layer.labels)
        label = '';
        if isfinite(frame.ids(j))
            label = sprintf('  %s%g',prefix,frame.ids(j));
        end
        set(layer.labels(j),'String',label,'Position',[xy.' 0]);
    end
    if ~isempty(layer.regions)
        region = frame.regions{j};
        if isempty(region)
            region = nan(2,1);
        end
        set(layer.regions(j),'XData',region(1,:),'YData',region(2,:),'Color',color);
    end
end
end
