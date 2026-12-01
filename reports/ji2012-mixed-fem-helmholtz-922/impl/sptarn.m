function [V, D] = sptarn(A, B, lb, rb)
% Compatibility replacement for SPTARN, which is not included in CALGO 922.
% The authors' manual, section 2, calls SPTARN on the generalized problem
% A*x = lambda*B*x from equation (1.1) and scans intervals [lb, rb).
% For this bundled small mesh, solve that same generalized problem directly.
% No eigenvalue or physical parameter is added or adjusted here.
  values = eig(full(A), full(B));
  finite = isfinite(real(values)) & isfinite(imag(values));
  near_real = abs(imag(values)) <= 100 .* eps(max(1, abs(real(values))));
  values(near_real) = real(values(near_real));
  in_interval = real(values) >= lb & real(values) < rb;
  D = values(finite & in_interval);
  V = [];
end
