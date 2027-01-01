function m = mode(x)
% Shim for MATLAB's built-in mode, which the authors' knn.m calls and which the Octave
% build in the sandbox does not provide (Octave core mode needs the statistics package,
% and the conda build's m-library lacks unique/fullfile). Written from MATLAB's documented
% rule: the most frequent value, the smallest one on ties. Uses only builtins.
x = sort(x(:));
n = numel(x);
if n == 0
  m = NaN;
  return;
end
best = x(1);
bestc = 0;
i = 1;
while i <= n
  j = i;
  while j < n && x(j+1) == x(i)
    j = j + 1;
  end
  c = j - i + 1;
  if c > bestc
    bestc = c;
    best = x(i);
  end
  i = j + 1;
end
m = best;
end
