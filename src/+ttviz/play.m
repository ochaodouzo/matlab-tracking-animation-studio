function player = play(sequence,result,style,visible)
%PLAY Open an initially paused tracking replay with an interactive timeline.
%   P = ttviz.play(S,R,STYLE) returns figure, axes, seek(k), step(n),
%   resume(), pause() and currentFrame(). Use [] for missing estimates.
%   Space toggles playback, arrows step by STYLE.frameStep, Home/End seek.
%   Click or drag the timeline to inspect any scan. Scrubbing pauses playback.
%   A fourth logical input controls window visibility (desktop by default).
%   Invalid input or scan indices raise an error. Close the figure to stop.

arguments
    sequence
    result = []
    style = ttviz.defaultStyle()
    visible (1,1) logical = usejava('desktop')
end
model = ttviz.prepare(sequence,result,style);
scene = buildScene(model,style);
fig = scene.figure;
count = numel(model.time);
index = 1;
clock = [];
try
    clock = timer('ExecutionMode','fixedSpacing','Period',max(0.001,round(1000/style.frameRate)/1000), ...
        'TimerFcn',@(~,~) tick());
    fig.DeleteFcn = @(~,~) disposeTimer();
    fig.WindowKeyPressFcn = @(~,event) keyPress(event.Key);
    button(0.29,'Previous',@(~,~) step(-1));
    toggleButton = button(0.44,'Play',@(~,~) toggle());
    button(0.59,'Next',@(~,~) step(1));
    [timeline,progress,playhead] = createTimeline(fig,style,count);
    fig.WindowButtonDownFcn = @beginScrub;
    fig.CurrentAxes = scene.axes;
    show(index);
    if visible
        fig.Visible = 'on';
    end
catch exception
    delete(fig);
    disposeTimer();
    rethrow(exception)
end
player = struct('figure',fig,'axes',scene.axes,'seek',@seek,'step',@step, ...
    'resume',@resume,'pause',@pausePlayback,'currentFrame',@currentFrame);

    function k = currentFrame()
        k = index;
    end

    function handle = button(left,label,callback)
        handle = uicontrol(fig,'Style','pushbutton','String',label,'Units','normalized', ...
            'Position',[left 0.015 0.12 0.05],'Callback',callback);
    end

    function show(k)
        index = k;
        updateFrame(scene,model,style,k);
        progress.XData = [1 k];
        playhead.XData = k;
        drawnow limitrate nocallbacks
    end

    function [fraction,inside] = timelinePoint()
        % Include the half of the thumb that extends beyond either end.
        point = hgconvertunits(fig,[fig.CurrentPoint 0 0],fig.Units,'pixels',fig);
        rect = getpixelposition(timeline,true);
        offset = point(1:2)-rect(1:2);
        fraction = offset(1)/max(rect(3),1);
        inside = all(offset >= [-6 0] & offset <= rect(3:4)+[6 0]);
    end

    function beginScrub(~,~)
        if count == 1 || ~ismember(fig.SelectionType,{'normal','open'})
            return
        end
        [fraction,inside] = timelinePoint();
        if ~inside
            return
        end
        pausePlayback();
        fig.WindowButtonMotionFcn = @dragScrub;
        fig.WindowButtonUpFcn = @endScrub;
        selectScan(fraction);
    end

    function dragScrub(~,~)
        selectScan(timelinePoint());
    end

    function endScrub(source,event)
        dragScrub(source,event);
        fig.WindowButtonMotionFcn = [];
        fig.WindowButtonUpFcn = [];
        drawnow nocallbacks
    end

    function selectScan(fraction)
        k = 1 + round(max(0,min(1,fraction))*(count-1));
        if k ~= index
            show(k);
        end
    end

    function seek(k)
        validateattributes(k,{'numeric'},{'scalar','real','integer','>=',1,'<=',count});
        pausePlayback();
        show(double(k));
    end

    function step(n)
        validateattributes(n,{'numeric'},{'scalar','real','finite','integer'});
        seek(max(1,min(count,index+double(n)*style.frameStep)));
    end

    function tick()
        if strcmp(clock.Running,'off')
            return
        end
        show(min(count,index+style.frameStep));
        if index == count
            pausePlayback();
        end
    end

    function resume()
        if strcmp(clock.Running,'on') || count == 1
            return
        end
        if index == count
            show(1);
        end
        toggleButton.String = 'Pause';
        start(clock);
    end

    function pausePlayback()
        if strcmp(clock.Running,'on')
            stop(clock);
        end
        toggleButton.String = 'Play';
    end

    function toggle()
        if strcmp(clock.Running,'on')
            pausePlayback();
        else
            resume();
        end
    end

    function keyPress(key)
        switch key
            case 'space'
                toggle();
            case 'leftarrow'
                step(-1);
            case 'rightarrow'
                step(1);
            case 'home'
                seek(1);
            case 'end'
                seek(count);
        end
    end

    function disposeTimer()
        if ~isempty(clock) && isvalid(clock)
            stop(clock);
            delete(clock);
        end
    end
end

function [track,progress,thumb] = createTimeline(fig,style,count)
last = max(2,count);
track = axes('Parent',fig,'Units','normalized','Position',[0.075 0.070 0.85 0.085], ...
    'XLim',[1 last],'YLim',[0 1],'Visible','off','HandleVisibility','off', ...
    'HitTest','off','PickableParts','none','Tag','replay-timeline');
disableDefaultInteractivity(track);
track.Toolbar.Visible = 'off';
railColor = 0.72*style.background + 0.28*style.foreground;
accent = style.palette(1,:);
if count == 1
    accent = railColor;
end
y = 0.32;
line(track,[1 last],[y y],'Color',railColor,'LineWidth',4,'Clipping','off');
progress = line(track,[1 1],[y y],'Color',accent,'LineWidth',4,'Tag','replay-progress');
thumb = line(track,1,y,'LineStyle','none','Marker','o','MarkerSize',9, ...
    'Color',accent,'MarkerFaceColor',accent,'Clipping','off','Tag','replay-playhead');
labelOptions = {'VerticalAlignment','top','Color',style.foreground,'FontSize',9,'Interpreter','none'};
text(track,1,0.98,'Scan 1',labelOptions{:},'HorizontalAlignment','left');
if count > 1
    text(track,count,0.98,sprintf('Scan %d',count),labelOptions{:},'HorizontalAlignment','right');
end
end
