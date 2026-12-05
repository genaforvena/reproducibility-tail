% Single-run driver from the authors' MovieLens runner and table method settings.
% MovieLens seed/split/delta: experiments/paper-experiments/movielens10M_run.m.
% IF-(0,1) is Algorithm 3 with gamma_1=0, gamma_2=1 (paper Section 4);
% rank is counted above 1e-6 and the result is compared at gap 1e-2 (Table 3).
% Solver options follow experiments/run_algs_table.m and
% solver/InFace_Extended_FW_sparse.m; MovieLens seed/split/delta follow
% experiments/paper-experiments/movielens10M_run.m.
rng(345);
load('movielens_10M.mat');
[train_data, test_data] = split_matcomp_instance(Omega, irow, jcol, Xobs_vec, 0.7);

mat_comp_instance = struct();
mat_comp_instance.X_obs_vec = train_data.Xobs_vec;
mat_comp_instance.irow = train_data.irow;
mat_comp_instance.jcol = train_data.jcol;
mat_comp_instance.irow_test = test_data.irow;
mat_comp_instance.jcol_test = test_data.jcol;
mat_comp_instance.X_test_vec = test_data.Xobs_vec;
mat_comp_instance.delta = 2.5932;

options = struct();
options.verbose = 1;
options.rel_opt_TOL = 10^-2;
options.abs_opt_TOL = -Inf;
options.bound_slack = 10^-6;
options.rank_TOL = 10^-6;
options.time_limit = 800;
options.max_iter = 40000;
options.prox_grad_tol = 10^-5;
options.svd_options.large_type = 'eigs';
options.svd_options.maxiter = 5000;
options.svd_options.tol = 10^-8;
options.svd_options.vector_stopping = 0;
options.svd_options.svd_test = 0;
options.last_toward = 0;
options.rank_peak = 0;
options.gamma_1 = 0;
options.gamma_2 = 1;
options.pre_start_full = 0;
options.alg_type = 'InFace';

[Z, history] = InFace_Extended_FW_sparse(mat_comp_instance, ...
    @Away_step_standard_sparse, @update_svd, options);
num_iters = history.num_iters;
best_lwbnd = max(history.lowerbnds(1:num_iters));
rel_gaps = (history.objvals(1:num_iters) - best_lwbnd) / best_lwbnd;
hit = find(rel_gaps < 10^-2, 1);
if isempty(hit), hit = num_iters; end
fprintf('RESULT iterations=%d hit=%d rank=%d obj=%.12g best_lwbnd=%.12g rel_gap=%.12g basis=own-history-lower-bound\n', ...
    num_iters, hit, history.ranks(hit), history.objvals(hit), ...
    best_lwbnd, rel_gaps(hit));
save('-mat7-binary', 'if01-result.mat', 'Z', 'history', 'hit', 'best_lwbnd', 'rel_gaps');
