function points = covarianceEllipse(covariance, confidence)
%COVARIANCEELLIPSE Return 65 centered boundary points for a 2-D Gaussian.
%   XY = ttviz.covarianceEllipse(C,A) returns a 2-by-65 closed contour at
%   probability A. C may be singular. Invalid input raises a validation
%   error or ttviz:InvalidCovariance. Add the projected mean to translate XY.

arguments
    covariance
    confidence (1,1) double {mustBeFinite,mustBeGreaterThan(confidence,0),mustBeLessThan(confidence,1)} = 0.95
end
[~, vectors, values] = checkedCovariance(covariance, 2);
values(values <= 64*eps(max(values))) = 0;
theta = linspace(0, 2*pi, 65);
if nnz(values) == 1
    radius = sqrt(2)*erfinv(confidence);
else
    radius = sqrt(-2*log1p(-confidence));
end
points = radius * vectors * (sqrt(values) .* [cos(theta); sin(theta)]);
points(:,end) = points(:,1);
end
