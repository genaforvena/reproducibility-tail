function [x, flag, relres, iter, resvec] = lsqr(A, b, tol, maxit, varargin)
%LSQR Solve A*x=b by the Paige-Saunders bidiagonalization iteration.
% Compatibility implementation for GNU Octave's missing MATLAB lsqr.
% Used by the authors' MovieLens centering routine with an explicit sparse A.
if nargin < 3 || isempty(tol), tol = 1e-6; end
if nargin < 4 || isempty(maxit), maxit = min(size(A)); end
b = b(:);
bnorm = norm(b);
x = zeros(size(A, 2), 1);
if bnorm == 0
    flag = 0; relres = 0; iter = 0; resvec = 0; return;
end
u = b / bnorm;
v = A' * u;
alpha = norm(v);
if alpha == 0
    flag = 0; relres = 1; iter = 0; resvec = bnorm; return;
end
v = v / alpha;
w = v;
phi_bar = bnorm;
rho_bar = alpha;
resvec = zeros(maxit + 1, 1);
resvec(1) = bnorm;
flag = 1;
for iter = 1:maxit
    u = A * v - alpha * u;
    beta = norm(u);
    if beta ~= 0, u = u / beta; end
    v = A' * u - beta * v;
    alpha = norm(v);
    if alpha ~= 0, v = v / alpha; end
    rho = hypot(rho_bar, beta);
    c = rho_bar / rho;
    s = beta / rho;
    theta = s * alpha;
    rho_bar = -c * alpha;
    phi = c * phi_bar;
    phi_bar = s * phi_bar;
    x = x + (phi / rho) * w;
    w = v - (theta / rho) * w;
    resvec(iter + 1) = abs(phi_bar);
    if resvec(iter + 1) <= tol * bnorm
        flag = 0;
        break;
    end
    if alpha == 0 && beta == 0
        flag = 0;
        break;
    end
end
resvec = resvec(1:iter + 1);
relres = resvec(end) / bnorm;
end
