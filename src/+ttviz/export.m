function export(sequence,result,style,filename,scans)
%EXPORT Write selected tracking scans to GIF, MP4, PNG, vector PDF or SVG.
%   ttviz.export(S,R,STYLE,FILE,SCANS) uses increasing MATLAB scan indices.
%   Omit SCANS for the last static scan or a movie sampled by frameStep
%   through the last scan. R may be []. Encoding needs no visible figure.
%   An unavailable MPEG-4 profile raises ttviz:VideoUnavailable. A failed
%   render leaves an existing destination intact until writing completes.

arguments
    sequence
    result
    style
    filename (1,1) string
    scans = []
end
model = ttviz.prepare(sequence,result,style);
[folder,base,ext] = fileparts(filename);
ext = lower(ext);
if strlength(base) == 0 || ~ismember(ext,[".gif",".mp4",".png",".pdf",".svg"]) || isfolder(filename)
    error('ttviz:InvalidFormat','Choose a GIF, MP4, PNG, PDF or SVG file.');
end
animation = ismember(ext,[".gif",".mp4"]);
count = numel(model.time);
if isempty(scans)
    scans = count;
    if animation
        scans = unique([1:style.frameStep:count, count]);
    end
end
if ~isnumeric(scans) || ~isreal(scans) || ~isvector(scans) || any(~isfinite(scans)) || ...
        any(scans ~= fix(scans) | scans < 1 | scans > count) || ...
        any(diff(double(scans)) <= 0) || (~animation && numel(scans) ~= 1)
    error('ttviz:InvalidScans','Choose increasing scan indices and exactly one scan for static output.');
end
scans = double(scans(:).');
if ext == ".mp4" && ~any(strcmp({VideoWriter.getProfiles().Name},'MPEG-4'))
    error('ttviz:VideoUnavailable','MPEG-4 is unavailable on this system. Choose a GIF destination.');
end
if strlength(folder) == 0
    folder = string(pwd);
elseif ~isfolder(folder)
    mkdir(folder);
end
temporary = string(tempname(folder)) + ext;
removeTemporary = onCleanup(@() removeFile(temporary));
scene = buildScene(model,style);
closeFigure = onCleanup(@() delete(scene.figure));
if animation
    writeAnimation(scene,model,style,scans,temporary,ext);
else
    updateFrame(scene,model,style,scans);
    switch ext
        case ".png"
            print(scene.figure,temporary,'-dpng','-r144');
        case ".pdf"
            print(scene.figure,temporary,'-dpdf','-vector');
        case ".svg"
            print(scene.figure,temporary,'-dsvg','-vector');
    end
end
[ok,message] = movefile(temporary,filename,'f');
if ~ok
    error('ttviz:WriteFailed','Could not move the completed export to %s. %s',filename,message);
end
end

function writeAnimation(scene,model,style,scans,filename,ext)
if ext == ".mp4"
    video = VideoWriter(filename,'MPEG-4');
    video.FrameRate = style.frameRate;
    open(video);
end
try
    for j = 1:numel(scans)
        updateFrame(scene,model,style,scans(j));
        rgb = print(scene.figure,'-RGBImage','-r96');
        if ext == ".mp4"
            % MPEG-4 expects even raster dimensions.
            height = size(rgb,1);
            width = size(rgb,2);
            rows = min(1:(height+mod(height,2)),height);
            columns = min(1:(width+mod(width,2)),width);
            writeVideo(video,rgb(rows,columns,:));
        else
            [indexed,map] = rgb2ind(rgb,256,'nodither');
            delay = max(0.01,round(100/style.frameRate)/100);
            if j == 1
                imwrite(indexed,map,filename,'gif','LoopCount',Inf,'DelayTime',delay);
            else
                imwrite(indexed,map,filename,'gif','WriteMode','append','DelayTime',delay);
            end
        end
    end
catch exception
    if ext == ".mp4"
        close(video);
    end
    rethrow(exception)
end
if ext == ".mp4"
    close(video);
end
end

function removeFile(filename)
if isfile(filename)
    delete(filename);
end
end
