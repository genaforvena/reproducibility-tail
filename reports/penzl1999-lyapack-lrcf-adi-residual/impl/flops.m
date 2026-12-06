function n = flops()
% LYAPACK 1.0 uses flops only for optional operation-count diagnostics.
% GNU Octave 10 removed MATLAB/Octave's historical flops counter. Returning
% zero preserves the demo's numerical path; flop totals are intentionally
% unavailable and are not part of the registered residual claim.
  n = 0;
end
