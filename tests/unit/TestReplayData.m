classdef TestReplayData < matlab.unittest.TestCase
    methods (TestClassSetup)
        function addSource(tc)
            root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root,'src')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root,'examples')));
        end
    end

    methods (Test)
        function importsBundledP1MAT(tc)
            root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
            [s,r] = ttviz.loadSequence(fullfile(root,'assets','demo_sequence.mat'));
            m = ttviz.prepare(s,r);
            tc.verifyEmpty(r);
            tc.verifyEqual(m.time,0:79);
            tc.verifyEqual(m.truth.frames{41}.xy,[300 300;200 200]);
            tc.verifyTrue(m.hasOracle);
        end

        function readsSeparateEstimateVariable(tc)
            [sequence,result] = example_estimates();
            file = [tempname '.mat'];
            save(file,'sequence','result');
            tc.addTeardown(@delete,file);
            [s,r] = ttviz.loadSequence(file);
            tc.verifyEqual(s,sequence);
            tc.verifyEqual(r,result);
        end

        function missingSequenceVariable(tc)
            file = [tempname '.mat'];
            unrelated = 17;
            save(file,'unrelated');
            tc.addTeardown(@delete,file);
            tc.verifyError(@() ttviz.loadSequence(file),'ttviz:InvalidFile');
        end

        function rejectsUnsupportedSchema(tc)
            s = example_estimates();
            s.meta.schemaVersion = "2.0";
            tc.verifyError(@() ttviz.prepare(s),'ttviz:InvalidSequence');
        end

        function rejectsRepeatedTime(tc)
            s = example_estimates();
            s.time(2) = s.time(1);
            tc.verifyError(@() ttviz.prepare(s),'ttviz:InvalidSequence');
        end

        function rejectsUnsupportedMeasurementUnits(tc)
            s = example_estimates();
            s.meta.units.measurement = "rad";
            tc.verifyError(@() ttviz.prepare(s),'ttviz:InvalidSequence');
        end

        function enforcesMeasurementShape(tc)
            s = example_estimates();
            s.measurements{3} = [];
            tc.verifyError(@() ttviz.prepare(s),'ttviz:InvalidSequence');
            s.measurements{3} = [Inf;0];
            tc.verifyError(@() ttviz.prepare(s),'ttviz:InvalidSequence');
        end

        function checksOracleAlignmentAndTruthMembership(tc)
            s = example_estimates();
            s.oracle = {1,1,zeros(1,0),1,1};
            ttviz.prepare(s);
            s.oracle{1} = 2;
            tc.verifyError(@() ttviz.prepare(s),'ttviz:InvalidSequence');
            s.oracle{1} = [1 0];
            tc.verifyError(@() ttviz.prepare(s),'ttviz:InvalidSequence');
        end

        function acceptsMeasurementOnlyAndEmptyScans(tc)
            s = rmfield(example_estimates(),'truth');
            m = ttviz.prepare(s);
            tc.verifyFalse(m.hasOracle);
            tc.verifyEmpty(m.truth.ids);
            tc.verifySize(m.measurements{3},[2 0]);
        end

        function projectsAllStatesAndCovariance(tc)
            [s,r] = example_estimates();
            H = [2 0 1 0; 0 3 0 1];
            s.sensor.H = H;
            style = ttviz.defaultStyle('diagnostic');
            m = ttviz.prepare(s,r,style);
            tc.verifyFalse(m.isPosition);
            tc.verifyEqual(m.truth.frames{1}.xy,H*s.truth{1}.x);
            obj = r.estimates{1};
            xy = H*obj.x;
            tc.verifyEqual(m.estimates.frames{1}.xy,xy);
            offsets = m.estimates.frames{1}.regions{1}-xy;
            scaled = sum(offsets .* ((H*obj.P*H.')\offsets),1);
            tc.verifyEqual(scaled,-2*log(0.05)*ones(1,65),'AbsTol',1e-11);
        end

        function isolatesUnlabeledAndTransientEstimates(tc)
            [s,r] = example_estimates();
            r = rmfield(r,'idsPersistent');
            m = ttviz.prepare(s,r);
            tc.verifyEmpty(m.estimates.ids);
            tc.verifySize(m.estimates.frames{4}.xy,[2 2]);
            tc.verifyTrue(isnan(m.estimates.frames{4}.ids(2)));
            tc.verifyEqual(m.estimates.frames{4}.columns,[0 0]);
        end

        function missingIDNeverJoinsPersistentTrail(tc)
            [s,r] = example_estimates();
            m = ttviz.prepare(s,r,ttviz.defaultStyle('diagnostic'));
            tc.verifyEqual(m.estimates.ids,21);
            tc.verifyTrue(all(isnan(m.estimates.history(:,3,1))));
            tc.verifyEqual(m.estimates.frames{4}.columns,[1 0]);
            tc.verifyEmpty(m.estimates.frames{4}.regions{2});
        end

        function persistentIDsSurviveInputReordering(tc)
            [s,r] = example_estimates();
            r.estimates{4}(2).id = 52;
            r.estimates{5} = r.estimates{4}([2 1]);
            m = ttviz.prepare(s,r);
            tc.verifyEqual(m.estimates.ids,[21 52]);
            tc.verifyEqual(m.estimates.frames{5}.columns,[2 1]);
            tc.verifyEqual(m.estimates.history(:,5,1),r.estimates{5}(2).x(1:2));
        end

        function recordsTargetBirthDeathAndAbsence(tc)
            s = example_estimates();
            s.truth{1} = [];
            s.truth{3} = [];
            s.truth{5} = [];
            m = ttviz.prepare(s);
            tc.verifyTrue(all(isnan(m.truth.history(:,[1 3 5],1)),'all'));
            tc.verifyEqual(m.truth.history(:,4,1),s.truth{4}.x(1:2));
        end

        function rejectsDuplicateStableIDs(tc)
            [s,r] = example_estimates();
            r.estimates{4}(2).id = r.estimates{4}(1).id;
            tc.verifyError(@() ttviz.prepare(s,r),'ttviz:InvalidResult');
            s.truth{1} = [s.truth{1} s.truth{1}];
            tc.verifyError(@() ttviz.prepare(s),'ttviz:InvalidSequence');
        end

        function rejectsMisalignedResults(tc)
            [s,r] = example_estimates();
            r.estimates = r.estimates(1:4);
            tc.verifyError(@() ttviz.prepare(s,r),'ttviz:InvalidResult');
        end

        function fixesBoundsAcrossVisibleSequence(tc)
            s = example_estimates();
            s.oracle = {1,1,zeros(1,0),1,1};
            s.measurements{1}(:,2) = [200;-200];
            s.oracle{1}(2) = 0;
            visible = ttviz.prepare(s);
            tc.verifyGreaterThan(visible.axisLimits(2),200);
            style = ttviz.defaultStyle();
            style.showClutter = false;
            hidden = ttviz.prepare(s,[],style);
            tc.verifyLessThan(hidden.axisLimits(2),20);
            style.axisLimits = [-12 12 -4 8];
            fixed = ttviz.prepare(s,[],style);
            tc.verifyEqual(fixed.axisLimits,style.axisLimits);
        end

        function handlesEmptyVisibleLayers(tc)
            s = example_estimates();
            style = ttviz.defaultStyle();
            style.showMeasurements = false;
            style.showTruth = false;
            model = ttviz.prepare(s,[],style);
            tc.verifyEqual(model.axisLimits,[-1 1 -1 1]);
        end

        function checksCovarianceAndConfidence(tc)
            tc.verifyError(@() ttviz.covarianceEllipse([1 1;0 1]),'ttviz:InvalidCovariance');
            tc.verifyError(@() ttviz.covarianceEllipse(diag([1 -0.01])),'ttviz:InvalidCovariance');
            xy = ttviz.covarianceEllipse(diag([4 0]),0.5);
            tc.verifyEqual(xy(2,:),zeros(1,65),'AbsTol',1e-12);
            tc.verifyEqual(max(xy(1,:)),2*sqrt(2)*erfinv(0.5),'AbsTol',1e-12);
            tc.verifyEqual(xy(:,end),xy(:,1));
            tc.verifyEqual(ttviz.covarianceEllipse(zeros(2),0.95),zeros(2,65));
        end

        function rejectsInvalidFullStateCovariance(tc)
            [s,r] = example_estimates();
            r.estimates{1}.P(4,4) = -2;
            tc.verifyError(@() ttviz.prepare(s,r),'ttviz:InvalidCovariance');
        end

        function leavesSourceInputsIntact(tc)
            [s,r] = example_estimates();
            beforeS = s;
            beforeR = r;
            for preset = ["paper","presentation","monochrome","diagnostic"]
                ttviz.prepare(s,r,ttviz.defaultStyle(preset));
            end
            tc.verifyEqual(s,beforeS);
            tc.verifyEqual(r,beforeR);
        end

        function rejectsBadStyle(tc)
            s = example_estimates();
            style = ttviz.defaultStyle();
            style.frameStep = 1.5;
            tc.verifyError(@() ttviz.prepare(s,[],style),'ttviz:InvalidStyle');
            style = ttviz.defaultStyle();
            style.axisLimits = [0 -10 0 10];
            tc.verifyError(@() ttviz.prepare(s,[],style),'ttviz:InvalidStyle');
        end
    end
end
