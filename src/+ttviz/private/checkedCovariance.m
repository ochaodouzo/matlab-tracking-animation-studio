function [matrix, vectors, values] = checkedCovariance(matrix, dimension)
if ~isnumeric(matrix) || ~isreal(matrix) || ~isequal(size(matrix),[dimension dimension]) || ...
        any(~isfinite(matrix(:)))
    error('ttviz:InvalidCovariance', 'Expected a finite real %d-by-%d covariance.', dimension, dimension);
end
matrix = full(double(matrix));
tol = 64 * eps(max(abs(matrix(:))));
if max(abs(matrix - matrix.'), [], 'all') > tol
    error('ttviz:InvalidCovariance', 'Covariance must be symmetric.');
end
matrix = 0.5*matrix + 0.5*matrix.';
[vectors, values] = eig(matrix, 'vector');
if any(values < -tol)
    error('ttviz:InvalidCovariance', 'Covariance must be positive semidefinite.');
end
values = max(0, values);
end
