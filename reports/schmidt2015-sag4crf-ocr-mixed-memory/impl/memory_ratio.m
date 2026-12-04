% Recompute the OCR Mixed-to-naive-SAG storage ratio from the paper's definition.
% Paper: Schmidt et al. (2015), Section 6, Table 1; Mixed stores node
% marginals and pairwise-feature gradients. The dataset and train split come
% from the authors' bundled example and misc/ocr.mat.
load('ocr.mat');

starts = find(([true; y(1:end-1) == 0]) & (y ~= 0));
ends = find((y ~= 0) & ([y(2:end) == 0; true]));
n_train = 0;
n_train_tokens = 0;
for i = 1:length(starts)
    if fold(starts(i)) ~= 0
        n_train = n_train + 1;
        n_train_tokens = n_train_tokens + ends(i) - starts(i) + 1;
    end
end

n_states = max(y);
n_features = size(X, 2) + 1; % example_SAG4CRF.m sets addBias = 1
n_weights = n_features * n_states + 2 * n_states + n_states^2;

% Same scalar storage units cancel in the ratio.
naive = n_train * n_weights;
mixed = n_train_tokens * n_states + n_train * n_states^2;
ratio = mixed / naive;
fprintf('VALUE OCR Mixed-to-naive-SAG memory ratio %.12f\n', ratio);
