function scene = buildScene(model,style)
fig = figure('Visible','off','Name','Tracking Animation Studio','NumberTitle','off', ...
    'MenuBar','none','ToolBar','none','Color',style.background,'InvertHardcopy','off', ...
    'Units','pixels','Position',[80 80 720 520], ...
    'PaperUnits','inches','PaperSize',[7.5 65/12],'PaperPosition',[0 0 7.5 65/12]);
try
    ax = axes('Parent',fig,'Position',[0.12 0.18 0.83 0.66],'NextPlot','add', ...
        'Color',style.background,'XColor',style.foreground,'YColor',style.foreground, ...
        'FontName','Arial','FontSize',style.fontSize,'TickDir','out','Box','off', ...
        'XGrid','on','YGrid','on','GridAlpha',0.13,'GridColor',style.foreground);
    ax.Toolbar.Visible = 'off';
    axis(ax,'equal');
    axis(ax,model.axisLimits);
    ax.XLimMode = 'manual';
    ax.YLimMode = 'manual';
    if model.isPosition
        xlabel(ax,'x (m)');
        ylabel(ax,'y (m)');
    else
        xlabel(ax,'Measurement coordinate 1 (m)');
        ylabel(ax,'Measurement coordinate 2 (m)');
    end
    title(ax,model.name,'Interpreter','none','Color',style.foreground,'FontSize',style.fontSize+4);
    scene.caption = subtitle(ax,' ','Color',style.foreground,'Interpreter','none');
    scene.figure = fig;
    scene.axes = ax;
    scene.clutter = line(ax,NaN,NaN,'LineStyle','none','Marker','.', ...
        'MarkerSize',13,'Color',style.clutterColor,'Tag','clutter');
    scene.measurements = line(ax,NaN,NaN,'LineStyle','none','Marker','+', ...
        'LineWidth',1.4,'MarkerSize',8,'Color',style.measurementColor,'Tag','measurements');
    scene.truth = objectHandles(ax,model.truth,style,true);
    scene.estimates = objectHandles(ax,model.estimates,style,false);
    uistack(scene.measurements,'top');
    legendHandles = gobjects(0);
    names = {};
    if style.showTruth && model.truth.maxCount > 0
        [legendHandles(end+1),names{end+1}] = key(ax,'Truth',style.palette(1,:), ...
            style.truthLineStyle,'o',~isempty(scene.truth.trails));
    end
    if style.showMeasurements
        label = 'Measurements';
        if model.hasOracle
            label = 'Detections';
        end
        legendHandles(end+1) = scene.measurements;
        names{end+1} = label;
        if style.showClutter && model.hasOracle
            legendHandles(end+1) = scene.clutter;
            names{end+1} = 'Clutter';
        end
    end
    if style.showEstimates && model.estimates.maxCount > 0
        [legendHandles(end+1),names{end+1}] = key(ax,'Estimate',style.estimateColor, ...
            style.estimateLineStyle,'d',~isempty(scene.estimates.trails));
        if style.showCovariance && any(cellfun(@(f) any(~cellfun(@isempty,f.regions)),model.estimates.frames))
            label = sprintf('%g%% Gaussian region',100*style.confidence);
            [legendHandles(end+1),names{end+1}] = key(ax,label,style.estimateColor,':','none',true);
        end
    end
    if ~isempty(legendHandles)
        lgd = legend(ax,legendHandles,names,'Location','southoutside','Orientation','horizontal', ...
            'NumColumns',min(3,numel(names)),'Box','off','TextColor',style.foreground);
        lgd.AutoUpdate = 'off';
    end
catch exception
    delete(fig);
    rethrow(exception)
end
end

function [handle,label] = key(ax,label,color,lineStyle,marker,drawLine)
if ~drawLine
    lineStyle = 'none';
end
handle = line(ax,NaN,NaN,'Color',color,'LineStyle',lineStyle,'Marker',marker, ...
    'MarkerSize',5,'LineWidth',1.6,'Tag','legend-key');
end

function layer = objectHandles(ax,group,style,isTruth)
lineStyle = style.estimateLineStyle;
marker = 'd';
color = style.estimateColor;
enabled = style.showEstimates;
prefix = 'estimate';
labelAlignment = 'top';
if isTruth
    lineStyle = style.truthLineStyle;
    marker = 'o';
    color = style.palette(1,:);
    enabled = style.showTruth;
    prefix = 'truth';
    labelAlignment = 'bottom';
end
layer.trails = gobjects(1,0);
layer.points = gobjects(1,0);
layer.labels = gobjects(1,0);
layer.regions = gobjects(1,0);
colors = [style.estimateColor; style.palette];
if isTruth
    colors = style.palette;
end
rows = mod(0:max(0,numel(group.ids)-1),size(colors,1))+1;
layer.colors = colors(rows,:);
if ~enabled
    return
end
if style.showHistory
    for j = 1:numel(group.ids)
        layer.trails(j) = line(ax,NaN,NaN,'LineStyle',lineStyle,'LineWidth',style.lineWidth, ...
            'Color',layer.colors(j,:),'Tag',[prefix '-trail']);
    end
end
for j = 1:group.maxCount
    if ~isTruth && style.showCovariance
        layer.regions(j) = line(ax,NaN,NaN,'LineStyle',':','LineWidth',1.4, ...
            'Color',color,'Tag','estimate-region');
    end
    layer.points(j) = line(ax,NaN,NaN,'LineStyle','none','Marker',marker,'MarkerSize',8, ...
        'MarkerFaceColor','none','LineWidth',2,'Color',color,'Tag',[prefix '-point']);
    if style.showLabels
        layer.labels(j) = text(ax,0,0,'','Color',style.foreground,'VerticalAlignment',labelAlignment, ...
            'Clipping','on','FontSize',max(1,style.fontSize-1),'Interpreter','none','Tag',[prefix '-label']);
    end
end
end
