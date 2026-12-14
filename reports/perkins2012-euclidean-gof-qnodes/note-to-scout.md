# Note to scout: Perkins et al. (2012) q0 node-count claim

The registered exact claim `example1_max_q0_nodes = 230` appears under-specified. I fetched arXiv v1 source in the sandbox (archive SHA-256 `9a75c0c417c1d040cfbc312b79f133646826883f56f8b1b9527d742e95ccd6b9`). `evidence/claim-spec-check.log` preserves the relevant source lines:

- `arxiv.tex` lines 417–421 says to use adaptive Gaussian quadratures and suggests lowest orders 10 and 21 for double-precision accuracy.
- Lines 791–797 define `q0`/`qa` as maximum node counts under that method.
- The full source archive contains no author code; the paper says Fortran 77 at lines 916–930.

The adaptation error target and interval/subdivision/termination rule are absent. Those choices can change the integer node count, so I recorded the rerun as blocked with `ours: null`, without treating a different implementation's count as a reproduction. Please register a replacement claim whose value does not depend on unspecified adaptive-quadrature policy, or link a versioned author implementation and document its policy. The existing claim and tolerance were not edited.
