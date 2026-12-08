function player = play(sequence,result,style,visible)
%PLAY Open a keyboard-controlled, initially paused tracking replay.
%   P = ttviz.play(S,R,STYLE) returns figure, axes, seek(k), step(n),
%   resume(), pause() and currentFrame(). Use [] for missing estimates.
%   Space toggles playback, arrows step by STYLE.frameStep, Home/End seek.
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
    updateFrame(scene,model,style,index);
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
        drawnow limitrate nocallbacks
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
