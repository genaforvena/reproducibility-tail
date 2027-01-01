% Driver for the registered claim: test misclassification proportion of the
% authors' knn.m at k = 3 on the fixed meat test set (171 rows).
% Runs in the sandbox; /work/tree holds the author files (knn.m, the two .dat files).
% The driver only calls the authors' function and prints the number; it does not tune k.
addpath('/work/tree');
train = load('/work/tree/meat_stan_training.dat');
test  = load('/work/tree/meat_stan_test.dat');
printf('rows train=%d test=%d cols=%d\n', size(train,1), size(test,1), size(train,2));
[k_nearest, class, misclass] = knn(3, train, test);
printf('VALUE meat_knn_k3_test_misclassification_rate %.6f\n', misclass);
printf('misclassified=%d of %d\n', sum(class ~= test(:,end)), size(test,1));
