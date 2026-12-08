function [sequence,result] = example_estimates()
%EXAMPLE_ESTIMATES A hand-authored display fixture with an anonymous estimate.
%   [S,R] = example_estimates() returns five scans and a separate result
%   with a persistent ID, a gap and optional covariance. These illustrative
%   states are supplied directly. No filtering or association is performed.

sequence.meta = struct('schemaVersion',"1.0",'frame',"Cartesian2D", ...
    'stateLayout',"[px; py; vx; vy]",'units',struct('time',"s",'position',"m"), ...
    'config',struct('name',"estimate overlays"));
sequence.time = 0:4;
sequence.truth = cell(1,5);
sequence.measurements = cell(1,5);
result.estimates = cell(1,5);
result.idsPersistent = true;
observed = [1.4 3.1 4.6 7.3 8.4; 2.2 1.9 2.9 3.1 4.5];
estimated = [1.1 2.9 4.7 6.7 8.8; 1.9 2.1 2.6 3.2 3.9];
for k = 1:5
    sequence.truth{k} = struct('id',1,'x',[1+2*(k-1); 2+0.5*(k-1); 2; 0.5]);
    sequence.measurements{k} = observed(:,k);
    result.estimates{k} = struct('id',21,'x',[estimated(:,k); 2; 0.4], ...
        'P',diag([0.35 0.15 0.1 0.1]));
end
sequence.measurements{3} = zeros(2,0);
result.estimates{3} = [];
result.estimates{4}(2) = struct('id',[],'x',[8; 1; 0; 0],'P',[]);
end
