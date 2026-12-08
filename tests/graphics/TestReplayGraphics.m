classdef TestReplayGraphics < matlab.unittest.TestCase
    methods (TestClassSetup)
        function addSource(tc)
            root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root,'src')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root,'examples')));
        end
    end

    methods (Test)
        function hundredScansReuseAxesAndHandles(tc)
            [s,r] = example_estimates();
            s.time = 0:99;
            s.truth = repmat(s.truth,1,20);
            s.measurements = repmat(s.measurements,1,20);
            r.estimates = repmat(r.estimates,1,20);
            style = ttviz.defaultStyle('diagnostic');
            p = ttviz.play(s,r,style,false);
            tc.addTeardown(@delete,p.figure);
            handles = findall(p.axes);
            bounds = [p.axes.XLim p.axes.YLim];
            for k = 1:100
                p.seek(k);
                tc.assertEqual([p.axes.XLim p.axes.YLim],bounds);
            end
            tc.verifyEqual(findall(p.axes),handles);
            tc.verifyEqual(p.currentFrame(),100);
            p.seek(3);
            tc.verifyEmpty(findobj(p.axes,'Tag','measurements').XData);
            trail = findobj(p.axes,'Tag','estimate-trail');
            tc.verifyNumElements(trail.XData,3);
            tc.verifyTrue(isnan(trail.XData(end)));
        end

        function playerControlsStepPauseAndStop(tc)
            [s,r] = example_estimates();
            style = ttviz.defaultStyle();
            style.frameStep = 2;
            style.frameRate = 12;
            p = ttviz.play(s,r,style,false);
            tc.addTeardown(@delete,p.figure);
            head = findall(p.figure,'Tag','replay-playhead');
            p.step(1);
            tc.verifyEqual(p.currentFrame(),3);
            tc.verifyEqual(head.XData,3);
            key = p.figure.WindowKeyPressFcn;
            key(p.figure,struct('Key','leftarrow'));
            tc.verifyEqual(p.currentFrame(),1);
            tc.verifyEqual(head.XData,1);
            p.resume();
            startTime = tic;
            while p.currentFrame() == 1 && toc(startTime) < 8
                pause(0.025);
            end
            p.pause();
            observed = p.currentFrame();
            tc.verifyGreaterThan(observed,1);
            tc.verifyEqual(head.XData,observed);
            pause(0.2);
            tc.verifyEqual(p.currentFrame(),observed);
            p.seek(5);
            p.step(1);
            tc.verifyEqual(p.currentFrame(),5);
            tc.verifyEqual(head.XData,5);
        end

        function scrubbingPausesAndSeeksLongSequence(tc)
            s = rmfield(example_estimates(),'truth');
            s.time = (0:10000).^2 / 100;
            s.measurements = repmat({zeros(2,0)},1,numel(s.time));
            s.measurements{7501} = [3;7];
            style = ttviz.defaultStyle();
            style.frameStep = 37;
            p = ttviz.play(s,[],style,false);
            f = p.figure;
            tc.addTeardown(@delete,f);
            track = findall(f,'Tag','replay-timeline');
            head = findall(track,'Tag','replay-playhead');
            progress = findall(track,'Tag','replay-progress');
            points = findobj(p.axes,'Tag','measurements');
            p.resume();
            pointAt(f,track,0.75,0.5);
            feval(f.WindowButtonDownFcn,f,[]);
            tc.verifyEqual(p.currentFrame(),7501);
            tc.verifyEqual(points.XData,3);
            tc.verifyTrue(contains(p.axes.Subtitle.String,'t = 562500 s'));
            tc.verifyEqual(progress.XData,[1 7501]);
            pointAt(f,track,0.25,0.5);
            feval(f.WindowButtonMotionFcn,f,[]);
            tc.verifyEqual(p.currentFrame(),2501);
            tc.verifyEqual(head.XData,2501);
            tc.verifyEmpty(points.XData);
            pointAt(f,track,-0.04,0.5);
            feval(f.WindowButtonMotionFcn,f,[]);
            tc.verifyEqual(p.currentFrame(),1);
            pointAt(f,track,1.04,0.5);
            feval(f.WindowButtonMotionFcn,f,[]);
            tc.verifyEqual(p.currentFrame(),10001);
            pointAt(f,track,0.5,0.5);
            feval(f.WindowButtonUpFcn,f,[]);
            tc.verifyEmpty(f.WindowButtonMotionFcn);
            tc.verifyEmpty(f.WindowButtonUpFcn);
            pause(0.3);
            tc.verifyEqual(p.currentFrame(),5001);
            tc.verifyEqual(head.XData,5001);
            tc.verifyEqual(progress.XData,[1 5001]);
        end

        function timelineFollowsWindowGeometry(tc)
            [s,r] = example_estimates();
            p = ttviz.play(s,r,ttviz.defaultStyle('presentation'),false);
            f = p.figure;
            tc.addTeardown(@delete,f);
            track = findall(f,'Tag','replay-timeline');
            f.Position(3:4) = [950 600];
            f.Units = 'normalized';
            drawnow
            pointAt(f,track,0.5,1.8);
            feval(f.WindowButtonDownFcn,f,[]);
            tc.verifyEqual(p.currentFrame(),1);
            tc.verifyEmpty(f.WindowButtonMotionFcn);
            pointAt(f,track,-0.003,0.32);
            feval(f.WindowButtonDownFcn,f,[]);
            tc.verifyNotEmpty(f.WindowButtonMotionFcn);
            feval(f.WindowButtonUpFcn,f,[]);
            pointAt(f,track,0.75,0.5);
            feval(f.WindowButtonDownFcn,f,[]);
            tc.verifyEqual(p.currentFrame(),4);
            f.Units = 'pixels';
            f.Position(3:4) = [510 390];
            drawnow
            pointAt(f,track,0.25,0.5);
            feval(f.WindowButtonUpFcn,f,[]);
            tc.verifyEqual(p.currentFrame(),2);
            tc.verifyEqual(f.CurrentAxes,p.axes);
        end

        function singleScanHasNoDragGesture(tc)
            s = example_estimates();
            s.time = s.time(1);
            s.measurements = s.measurements(1);
            s.truth = s.truth(1);
            p = ttviz.play(s,[],ttviz.defaultStyle(),false);
            f = p.figure;
            tc.addTeardown(@delete,f);
            track = findall(f,'Tag','replay-timeline');
            pointAt(f,track,0.95,0.5);
            feval(f.WindowButtonDownFcn,f,[]);
            tc.verifyEqual(p.currentFrame(),1);
            tc.verifyEmpty(f.WindowButtonMotionFcn);
            tc.verifyEmpty(f.WindowButtonUpFcn);
            tc.verifyEqual(findall(track,'Tag','replay-playhead').XData,1);
        end

        function absentOracleKeepsNeutralMeasurements(tc)
            [s,r] = example_estimates();
            style = ttviz.defaultStyle('diagnostic');
            style.showClutter = false;
            p = ttviz.play(s,r,style,false);
            tc.addTeardown(@delete,p.figure);
            p.seek(4);
            tc.verifyEqual(findobj(p.axes,'Tag','measurements').XData,s.measurements{4}(1,:));
            tc.verifyTrue(isempty(findobj(p.axes,'Tag','clutter').XData) || ...
                all(isnan(findobj(p.axes,'Tag','clutter').XData)));
            tc.verifyEqual(numel(findobj(p.axes,'Tag','estimate-point')),2);
            p.seek(3);
            labels = findobj(p.axes,'Tag','estimate-label');
            tc.verifyTrue(all(cellfun(@isempty,{labels.String})));
        end

        function gifChangesFramesAndOverwritesCleanly(tc)
            [s,r] = example_estimates();
            folder = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            file = fullfile(folder.Folder,'preview.gif');
            style = ttviz.defaultStyle('diagnostic');
            ttviz.export(s,r,style,file,[1 3 5]);
            info = imfinfo(file);
            tc.verifyNumElements(info,3);
            tc.verifyEqual([info.Width],repmat(info(1).Width,1,3));
            tc.verifyEqual([info.Height],repmat(info(1).Height,1,3));
            [a,ma] = imread(file,1);
            [b,mb] = imread(file,3);
            tc.verifyFalse(isequal(ind2rgb(a,ma),ind2rgb(b,mb)));
            ttviz.export(s,r,style,file,[2 4]);
            tc.verifyNumElements(imfinfo(file),2);
            tc.verifyError(@() ttviz.export(s,r,style,file,[3 2]),'ttviz:InvalidScans');
            tc.verifyNumElements(imfinfo(file),2);
        end

        function staticRasterAndVectorOutputs(tc)
            [s,r] = example_estimates();
            folder = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            style = ttviz.defaultStyle('diagnostic');
            for ext = ["png","pdf","svg"]
                file = fullfile(folder.Folder,"scan."+ext);
                ttviz.export(s,r,style,file,4);
                switch ext
                    case "png"
                        img = imread(file);
                        tc.verifyGreaterThan(size(img,1),300);
                        tc.verifyGreaterThan(numel(unique(img(:))),20);
                    case "pdf"
                        fid = fopen(file,'rb');
                        cleaner = onCleanup(@() fclose(fid));
                        tc.verifyEqual(char(fread(fid,4,'*char').'),'%PDF');
                        clear cleaner
                    case "svg"
                        content = fileread(file);
                        tc.verifyTrue(contains(content,'<svg'));
                        tc.verifyFalse(contains(content,'<image '));
                end
            end
        end

        function mp4OrDocumentedUnsupportedProfile(tc)
            [s,r] = example_estimates();
            folder = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            file = fullfile(folder.Folder,'scan.mp4');
            style = ttviz.defaultStyle();
            if ~any(strcmp({VideoWriter.getProfiles().Name},'MPEG-4'))
                tc.verifyError(@() ttviz.export(s,r,style,file),'ttviz:VideoUnavailable');
                return
            end
            ttviz.export(s,r,style,file,[1 3 5]);
            reader = VideoReader(file);
            count = 0;
            while hasFrame(reader)
                frame = readFrame(reader);
                count = count + 1;
            end
            tc.verifyEqual(count,3);
            tc.verifyEqual(size(frame,3),3);
            tc.verifyEqual(reader.FrameRate,style.frameRate,'AbsTol',0.05);
        end
    end
end

function pointAt(fig,track,x,y)
% Drive the figure's pointer callbacks at a fraction of the displayed track.
rect = getpixelposition(track,true);
pixel = rect(1:2)+[x y].*rect(3:4);
point = hgconvertunits(fig,[pixel 0 0],'pixels',fig.Units,fig);
fig.CurrentPoint = point(1:2);
end
