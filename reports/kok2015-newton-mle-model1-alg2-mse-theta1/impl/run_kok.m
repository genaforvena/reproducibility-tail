function mse = run_kok(startAt, endAt, resultFile, emitValue)
% Driver for the registered Table 1 Model 1 ALG2 MSE claim.
% Model and initialization are copied from the authors' RUNME_example1.m
% (model (22), Table 1 setup; Kok et al. 2015, Section 5.1). The estimator
% itself is the authors' unchanged newtonOpt/objectiveGradHess code, which
% implements the Section 3 linearization approximation (Algorithm 2).
% The authors' optional trace plot is skipped because RUNME_example1(0,i)
% errors while plotting an empty NUM trace in the headless Octave runtime.

if nargin < 1
    startAt = 1;
end
if nargin < 2
    endAt = 100;
end
if nargin < 3 || isempty(resultFile)
    resultFile = '/work/run-kok-results.tsv';
end
if nargin < 4
    emitValue = true;
end
addpath('/work/source/linearizationApproximation/tools');
if startAt == 1 || ~exist(resultFile, 'file')
    results = zeros(0, 3);
else
    results = dlmread(resultFile, '\t');
end
for iDataSet = startAt:endAt
    dataFile = sprintf('/work/source/data/example1_T1000/data%d.txt', iDataSet);
    data = load(dataFile);
    y = data(:, 2)';

    model.A = 1;
    model.Q = 1;
    model.R = 0.01;
    model.x0 = 0;
    model.P0 = 1;
    model.case = 1;
    theta0 = [0.7; 0];

    theta = newtonOpt(model, y, theta0);
    theta1 = theta(1);
    squaredError = (theta1 - 0.5)^2;
    results = [results; iDataSet, theta1, squaredError];
    dlmwrite(resultFile, [iDataSet, theta1, squaredError], '-append', ...
             'delimiter', '\t', 'precision', '%.17g');
    fprintf('DATASET %d THETA1 %.17g SQUARED_ERROR %.17g\n', ...
            iDataSet, theta1, squaredError);
end
mse = mean(results(:, 3));
if emitValue
    fprintf('VALUE model1_alg2_mse_theta1 %.17g\n', mse);
end
end
